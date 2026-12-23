#!/usr/bin/env python3
"""Tests spot-build against pretend `aws` and `gh` commands: nothing is reached, nothing is billed.
Run: python3 aws-builder/test_spot_build.py"""
import json, os, stat, subprocess, sys, tempfile, unittest

HERE = os.path.dirname(os.path.abspath(__file__))

# One program plays both commands. Its state is a JSON file; `plan` says what goes wrong.
FAKE = r'''#!@PYTHON@
import json, os, sys
path = os.environ["FAKE_STATE"]
s = json.load(open(path))
a, plan = sys.argv[1:], s["plan"]
s["calls"].append([os.path.basename(sys.argv[0])] + a)
def end(out="", code=0, err=""):
    json.dump(s, open(path, "w"))
    print(out if isinstance(out, str) else json.dumps(out)); sys.stderr.write(err); sys.exit(code)
def opt(n): return a[a.index(n) + 1]
if os.path.basename(sys.argv[0]) == "aws":
    c = a[1]
    if c == "get-caller-identity": end({"Account": "123456789012", "Arn": plan.get("arn", "arn:aws:iam::123456789012:user/x")})
    if c == "assume-role": end({"Credentials": {"AccessKeyId": "a", "SecretAccessKey": "b", "SessionToken": "c"}})
    if c == "describe-stacks": end({"Stacks": [{"Outputs": [{"OutputKey": k, "OutputValue": v} for k, v in
        {"Subnets": "s1,s2,s3", "SecurityGroup": "sg", "LaunchTemplate": "lt", "DeadlineRole": "role"}.items()]}]})
    if c == "describe-images": end({"Images": [{"ImageId": "ami-old", "Name": "o", "CreationDate": "1"}, {"ImageId": "ami-new", "Name": "n", "CreationDate": "2"}]})
    if c == "describe-spot-price-history": end({"SpotPriceHistory": [{"SpotPrice": "0.3158"}]})
    if c == "run-instances":
        if "--instance-market-options" in a and plan.get("no_room", 0) > 0:
            plan["no_room"] -= 1; end("", 254, "An error occurred (InsufficientInstanceCapacity) when calling RunInstances")
        n = f"i-{len(s['machines'])}"
        jit = json.load(open(opt("--user-data")[7:]))
        s["machines"][n] = {"state": "running", "jit": jit["jit"], "image": opt("--image-id")}
        end({"Instances": [{"InstanceId": n, "Placement": {"AvailabilityZone": "z"}}]})
    if c == "create-schedule":
        if plan.get("no_schedule"): end("", 254, "AccessDenied")
        s["schedules"].append(opt("--name")); end({})
    if c == "delete-schedule": s["schedules"].remove(opt("--name")); end()
    if c == "terminate-instances":
        for i in a[a.index("--instance-ids") + 1:a.index("--region")]: s["machines"][i]["state"] = "terminated"
        end({})
    if c == "describe-instances":
        if plan.get("drop", 0) > 0: plan["drop"] -= 1; end("", 255, "Could not connect to the endpoint URL")
        out = []
        asked = a[a.index("--instance-ids") + 1:a.index("--region")] if "--instance-ids" in a else list(s["machines"])
        for i, m in s["machines"].items():
            if i not in asked: continue
            mine = [j for j in s["jobs"] if j["runner_name"] == m["jit"]]
            if m["state"] == "running" and mine and mine[0]["status"] == "completed":
                m["state"] = "terminated"  # It turned itself off.
            if m["state"] == "running" and (plan.get("take") == i and mine or plan.get("take_idle") == i):
                m.update(state="terminated", why="Server.SpotInstanceTermination")
                for j in mine: j.update(status="completed", conclusion="failure")
            out.append({"InstanceId": i, "State": {"Name": m["state"]}, "StateReason": {"Code": m.get("why", "")}, "InstanceType": "m5.4xlarge", "LaunchTime": "t"})
        end({"Reservations": [{"Instances": out}]})
else:
    if a[:2] == ["workflow", "run"]:
        f = dict(x.split("=", 1) for x in a if "=" in x)
        s["fields"] = f
        n = {"routing": 3, "check": 5, "ci": 1}[f["kind"]] if f["part"] == "all" else 1
        s["jobs"] = [{"id": i, "name": f"j{i}", "labels": [f["runner_label"]], "status": "queued", "conclusion": None, "runner_name": None} for i in range(n)]
        end()
    p, method = a[3], a[2]
    if p.endswith("generate-jitconfig"):
        b = json.load(sys.stdin); s["runners"].append(b["name"])
        end({"runner": {"id": len(s["runners"])}, "encoded_jit_config": b["name"]})
    if "/actions/runners/" in p: end()
    if p.endswith("/cancel"): s["cancelled"] = True; end()
    if p.endswith("/rerun"):
        j = s["jobs"][int(p.split("/")[-2])]; j.update(status="queued", conclusion=None, runner_name=None); end()
    if p.endswith("/rerun-failed-jobs"): end("", 1, "not in this test")
    if "/jobs?" in p:
        # Each machine that runs takes one waiting job; the look after that finds it done.
        for j in s["jobs"]:
            if j["status"] == "in_progress" and j["runner_name"] != s["machines"].get(plan.get("take"), {}).get("jit"):
                j.update(status="completed", conclusion=plan.get("result", "success"))
        busy = {j["runner_name"] for j in s["jobs"]}
        for i, m in s["machines"].items():
            for j in s["jobs"]:
                if m["state"] == "running" and i != plan.get("take_idle") and m["jit"] not in busy and j["status"] == "queued":
                    j.update(status="in_progress", runner_name=m["jit"]); busy.add(m["jit"])
        end({"jobs": s["jobs"]})
    if "/runs?" in p: end({"workflow_runs": [{"id": 7, "html_url": "https://run/7", "created_at": "9999"}] if s["jobs"] else []})
    if p.endswith("/runs/7"):
        done = all(j["status"] == "completed" for j in s["jobs"])
        end({"status": "completed" if done else "in_progress", "conclusion": ("success" if all(j["conclusion"] == "success" for j in s["jobs"]) else "failure") if done else None})
end("", 99, "unexpected: " + " ".join(sys.argv))
'''


class SpotBuild(unittest.TestCase):
    def go(self, *args, **plan):
        with tempfile.TemporaryDirectory() as d:
            for name in ("aws", "gh"):
                f = os.path.join(d, name)
                with open(f, "w") as out:
                    out.write(FAKE.replace("@PYTHON@", sys.executable))
                os.chmod(f, stat.S_IRWXU)
            state = os.path.join(d, "state.json")
            with open(state, "w") as f:
                json.dump({"plan": plan, "calls": [], "machines": {}, "schedules": [], "runners": [], "jobs": []}, f)
            env = {**os.environ, "PATH": d + ":" + os.environ["PATH"], "FAKE_STATE": state, "SPOT_BUILD_POLL": "0.05"}
            r = subprocess.run([sys.executable, os.path.join(HERE, "spot-build"), *args], capture_output=True, text=True, env=env, timeout=20)
            self.out = r.stdout + r.stderr
            with open(state) as f:
                self.s = json.load(f)
            return r.returncode

    def nothing_left(self):
        self.assertEqual({m["state"] for m in self.s["machines"].values()} - {"terminated"}, set(), self.out)
        self.assertEqual(self.s["schedules"], [], self.out)

    def test_a_build_gets_a_machine_per_job_and_leaves_none(self):
        self.assertEqual(self.go("run", "--ref", "b"), 0, self.out)
        self.assertEqual(len(self.s["machines"]), 3)
        self.assertEqual({m["image"] for m in self.s["machines"].values()}, {"ami-new"})
        self.assertEqual(self.s["fields"]["machine"], "aws")
        self.nothing_left()

    def test_failed_tests_are_a_failure_and_are_not_run_again(self):
        self.assertEqual(self.go("run", "--ref", "b", "--part", "lint", result="failure"), 1, self.out)
        self.assertEqual(len(self.s["machines"]), 1)
        self.nothing_left()

    def test_a_machine_aws_takes_back_is_replaced(self):
        self.assertEqual(self.go("run", "--ref", "b", take="i-1"), 0, self.out)
        self.assertEqual(len(self.s["machines"]), 4)
        self.nothing_left()

    def test_a_machine_taken_back_before_its_job_is_replaced_even_in_a_long_build(self):
        self.assertEqual(self.go("run", "--ref", "b", "--kind", "check", take_idle="i-1"), 0, self.out)
        self.assertEqual(len(self.s["machines"]), 6)
        self.nothing_left()

    def test_a_long_build_is_not_started_again_by_itself(self):
        self.assertEqual(self.go("run", "--ref", "b", "--kind", "check", take="i-1"), 1, self.out)
        self.assertEqual(len(self.s["machines"]), 5)
        self.assertIn("not the code's failure", self.out)
        self.nothing_left()

    def test_a_full_zone_means_another_zone(self):
        self.assertEqual(self.go("run", "--ref", "b", "--part", "lint", no_room=2), 0, self.out)
        self.nothing_left()

    def test_no_room_anywhere_cancels_the_run(self):
        self.assertEqual(self.go("run", "--ref", "b", "--capacity-tries", "2", no_room=99), 3, self.out)
        self.assertTrue(self.s.get("cancelled"))
        self.assertEqual(self.s["machines"], {})

    def test_full_price_only_when_asked(self):
        self.assertEqual(self.go("run", "--ref", "b", "--part", "lint", "--capacity-tries", "1", "--on-demand", no_room=99), 0, self.out)
        self.nothing_left()

    def test_a_machine_without_its_deadline_does_not_stay(self):
        self.assertEqual(self.go("run", "--ref", "b", no_schedule=True), 3, self.out)
        self.assertEqual([m["state"] for m in self.s["machines"].values()], ["terminated"])
        self.assertTrue(self.s.get("cancelled"))

    def test_a_dropped_connection_does_not_cancel_a_build(self):
        self.assertEqual(self.go("run", "--ref", "b", "--part", "lint", drop=3), 0, self.out)
        self.assertFalse(self.s.get("cancelled"))
        self.nothing_left()

    def test_the_root_user_is_told_why_not(self):
        self.assertEqual(self.go("run", "--ref", "b", arn="arn:aws:iam::123456789012:root"), 3)
        self.assertIn("root user", self.out)

    def test_an_unknown_part_starts_nothing(self):
        self.assertEqual(self.go("run", "--ref", "b", "--part", "core"), 3)
        self.assertEqual(self.s["jobs"], [])

    def test_stop_terminates_everything(self):
        self.assertEqual(self.go("stop"), 0, self.out)
        self.assertIn("nothing was running", self.out)


if __name__ == "__main__":
    unittest.main()
