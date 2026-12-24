# Builds on AWS spot machines

Runs `build.yml` on `m5.4xlarge` spot machines (16 vCPUs, 64 GB, x86-64 Linux) instead of SC-Builder,
GitHub's machine that is billed by the minute. One command starts the build, gives each job a
machine of its own, waits, and leaves nothing running:

```sh
aws-builder/spot-build run --ref <branch of routing-solidcraft>
```

The jobs, logs and summaries are on GitHub as before. It is x86-64 Linux only: macOS, Windows and ARM
builds stay where they are.

## Set up (once)

1. Tools: `brew install awscli hashicorp/tap/packer`, and `gh`, signed in with admin rights on
   `CAMCarve/routing`.
2. The AWS side needs an administrator once. In the AWS console, signed in as one (the root user will
   do for this step), open CloudShell in us-west-2, upload `stack.yml` and run:

   ```sh
   aws iam create-service-linked-role --no-cli-pager --aws-service-name spot.amazonaws.com   # "has been taken" is fine
   aws cloudformation deploy --region us-west-2 --stack-name routing-builder \
     --template-file stack.yml --capabilities CAPABILITY_NAMED_IAM
   ```

   It makes the network, the launch template and the roles, and costs nothing. (`spot-build deploy`
   does the same from a computer that is signed in as an administrator.)
3. In IAM, make a user with console access in the group `routing-builder`, and give it MFA. It can
   start and end build machines and make their image, nothing else. Then `aws login --region
   us-west-2` signs this computer in as that user, through the browser. No key is stored, and none
   belongs in a chat, this repository or GitHub.
4. In Service Quotas, look at EC2's "All Standard (A, C, D, H, I, M, R, T, Z) Spot Instance
   Requests" in us-west-2. It counts vCPUs: 16 for one job, **48 for a PR build**, 80 for `kind=check`.
   New accounts often have less; an increase is free and may take a day.
5. `aws-builder/spot-build image` makes the machine image. About $0.05, then about $0.50 a month.

A budget alert in AWS Billing (say $20 a month) is worth the minute it takes.

## Use

| Command | What it does |
| --- | --- |
| `spot-build run --ref B` | a PR build (`lint`, `engine`, `window`: three machines) |
| `spot-build run --ref B --part lint` | one part, one machine |
| `spot-build run --ref routing --kind check -f base=main -f clippy_all=true` | the phase-end check, five machines |
| `spot-build status`, `status --log <instance>` | what is running; a machine's boot messages |
| `spot-build stop` | terminate every build machine now |

The daily limits of `AGENTS.md` section 5 on the long builds hold here too. Ctrl-C cancels the build
and terminates its machines.

**AWS can take a spot machine back**, with two minutes' notice. A machine without a job yet is
replaced. A PR build's lost jobs start again once on new machines (`--retries`); a long build's
don't, because a rerun counts against the day. **When there is no spot machine to have**, it tries
three zones, five times, a minute apart, then cancels the run. `--on-demand` then pays the full
price, about twice as much.

## What ends a machine

Each of these alone is enough. Turning off is terminating, and the disk goes too.

1. Its job ends.
2. It has had no job for 10 minutes.
3. Its time is up: a little more than the job's own limit in `build.yml` (190 to 365 minutes).
4. A timer in the image, at 385 minutes, even if nothing else on the machine started.
5. A schedule in AWS, outside the machine, 15 minutes after 3.
6. `spot-build` itself, when the build ends, fails or is stopped.

## Update

- **Rust, the runner or Ubuntu**: change the versions in `image/builder.pkr.hcl` (the runner's with
  its SHA-256 from its release page), then `spot-build image`. The newest image is used from then on.
  After a good build, `spot-build image --prune` removes the older ones. Make a new image about
  monthly for Ubuntu's fixes. A Rust the image lacks is installed during the build.
- **`stack.yml`**: step 2 of the set-up again.

## Remove everything

`spot-build stop`, then with the admin sign-in: deregister the `routing-builder-*` images with their
snapshots (EC2, AMIs), and `aws cloudformation delete-stack --stack-name routing-builder --region us-west-2`.

## Safety

The repository is public, so a stranger's pull request must never reach a machine.

- No machine waits for work. One exists only while a build started by someone with write access
  runs, takes one job and is gone.
- Its label is random and new for every build, and the machine itself refuses any job but
  `build.yml` started by hand (`image/files/job-started.sh`).
- It has no AWS permissions and no stored secret. Nothing can connect to it; it reaches out over
  HTTPS only. The build's user has no `sudo` and can't read the machine's metadata.
- `spot-build` works as a role that can start only this machine type from these images, and end only
  machines tagged `Project=routing-builder`.

## Cost

Looked up 2026-12-23. Spot prices move: `run` prints the current one.

| | GitHub SC-Builder | AWS m5.4xlarge spot, us-west-2 |
| --- | --- | --- |
| Machine, an hour | $2.52 ($0.042 a minute) | $0.316 |
| Disk (200 GB gp3, faster) and address, an hour | included | about $0.07 |
| **An hour** | **$2.52** | **about $0.38** |
| A PR build, about 40 machine-minutes | $1.68 | about $0.26 |
| December to the 23rd, 870 minutes | $36.53, of which $20.00 billed | about $5.60 |
| Standing, a month | none | about $0.50 for the image |

The AWS figures in the last rows assume the same build times. Measured on 2026-12-23, the same part
(`lint`) with nothing saved from earlier builds, on two different commits:

| | SC-Builder | AWS |
| --- | --- | --- |
| Preparing the machine | 121 s | under 1 s |
| Format, Clippy and the repository checks | 833 s | 1,040 s |
| The whole job | 16.8 min | 18.4 min |
| Billed | 17 min, $0.71 | 19.4 min with starting and ending, about $0.12 |

So an m5 core is about a quarter slower, the ready-made image wins most of that back, and the build
costs about a sixth. GitHub's standard machines stay free for this public repository, and GitHub does not
bill for self-hosted ones.

Sources: CAMCarve's GitHub billing report; [AWS spot prices](https://aws.amazon.com/ec2/spot/pricing/);
[EBS](https://aws.amazon.com/ebs/pricing/) (its page names no region for the rates used);
[public IPv4](https://aws.amazon.com/vpc/pricing/);
[GitHub's Actions prices](https://resources.github.com/actions/2026-pricing-changes-for-github-actions/).

## Check a change

```sh
python3 aws-builder/test_spot_build.py          # against pretend aws and gh commands; about 30 s
packer init aws-builder/image && packer validate -syntax-only aws-builder/image
cfn-lint aws-builder/stack.yml
shellcheck aws-builder/image/provision.sh aws-builder/image/files/*.sh scripts/github-machine.sh
actionlint .github/workflows/build.yml
```
