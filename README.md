# MindCircuit DevOps Lab (Batch 18D)

A small Java web application used to practise a full CI/CD flow:
**Git → Jenkins → Maven → Tomcat**, with SonarQube, Nexus and Docker ready to be added.

The website is the proof the pipeline works. It shows the Jenkins build number,
Git commit, build time and server details of whatever version is currently deployed.

## Architecture

```
Developer ──push──▶ GitHub ──webhook──▶ Jenkins
                                          │
                        ┌─────────────────┼──────────────────┐
                        ▼                 ▼                  ▼
                  git checkout     mvn clean install     archive WAR
                                          │
                                          ▼
                                 deploy to Tomcat 9
                                 http://<tomcat-ip>:8090/b18app/
```

## Repository layout

```
.
├── Jenkinsfile                      # Pipeline as code
├── pom.xml                          # Maven build, WAR packaging, Sonar and Nexus settings
├── .gitignore
├── README.md
└── src/main/webapp
    ├── index.jsp                    # The website
    └── WEB-INF
        └── web.xml                  # Servlet 4.0 descriptor (Tomcat 9)
```

> Maven only packages JSP files from `src/main/webapp`. Keep this folder layout.

## Pipeline stages

| Stage | What it does |
|-------|--------------|
| `git checkout` | Clones the `main` branch and records the short commit ID |
| `Build Artifact` | Runs `mvn clean install`, passing the build number and commit into the WAR manifest |
| `Archive Artifact` | Stores `target/*.war` in Jenkins with a fingerprint |
| `deploy` | Deploys the WAR to Tomcat 9 under the `/b18app` context |

Two optional stages (SonarQube scan, Nexus publish) are commented out in the `Jenkinsfile`.
Enable them once those servers are configured.

## Run it locally

Requirements: JDK 11 or newer, Maven 3.8+.

```bash
mvn clean package
# copy target/devops-24.2.0.war into <tomcat>/webapps/b18app.war, start Tomcat, then open:
# http://localhost:8080/b18app/
```

A local build shows "local build" and "HEAD" on the site. A Jenkins build shows
real values such as `#12` and `a1b2c3d`.

## Jenkins setup checklist

1. Install plugins: Pipeline, Git, **Deploy to container**, Timestamper, Workspace Cleanup.
2. Add Maven under *Manage Jenkins → Tools*, or install it on the agent.
3. Add a credential with ID `tomcat` (a Tomcat user with the `manager-script` role).
4. Edit `REPO_URL` and `TOMCAT_URL` at the top of the `Jenkinsfile` to match your setup.
5. Create a *Pipeline script from SCM* job pointing at this repo.
6. Add a GitHub webhook to `http://<jenkins-ip>:8080/github-webhook/` and tick
   *GitHub hook trigger* in the job.

### Tomcat user (`conf/tomcat-users.xml`)

```xml
<role rolename="manager-script"/>
<user username="deployer" password="CHANGE_ME" roles="manager-script"/>
```

## Practice roadmap

- [ ] Level 1: GitHub webhook, break and fix a build, add `post` notifications
- [ ] Level 2: SonarQube scan and quality gate, publish the WAR to Nexus
- [ ] Level 3: Dockerfile for the WAR, push image to a registry, run it from Jenkins
- [ ] Level 4: Terraform for the EC2 server, Ansible for Tomcat
- [ ] Level 5: Prometheus and Grafana, rollback to an earlier build

## Security notes

- Never commit passwords or tokens. Use Jenkins credentials.
- Pin the `maven.build.timestamp` and plugin versions for repeatable builds.
- Restrict the Tomcat manager and Jenkins ports in your cloud security group to your own IP.
