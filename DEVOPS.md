# WebScraper Pro DevOps lab

Run the commands manually in Windows PowerShell from the repository. The PDF uses QuizMaster as its example. WebScraper Pro uses Maven and Java 17 to build a runnable JAR, serves HTTP on port 8080, and uses a separate MySQL container. Use `Win+Shift+S` to capture the listed screens and save them in the `WebScraper Evidence` folder beside the repository.

## 1. Check the tools

Start Docker Desktop with Linux containers and open a fresh PowerShell window. Install Git for Windows and have JDK 17 or later and Maven 3.9 available. Jenkins has its own Java requirement. If Jenkins is on this PC, use port 8081 for Jenkins so the application can use 8080. Jenkins's build agent needs Git, Maven, a JDK, and access to a running Docker engine under the account that runs the build. [Docker Desktop for Windows](https://docs.docker.com/desktop/setup/install/windows-install/) · [Jenkins on Windows](https://www.jenkins.io/doc/book/installing/windows/)

```powershell
Set-Location -LiteralPath 'C:\Users\NITHIN\Downloads\New folder\-WebScraper-Pro'
git --version
mvn -v
docker version
docker compose version
```

In `docker version`, check that both Client and Server are reported. Close any local WebScraper process currently using port 8080. Compose runs its own MySQL server and does not publish the database port.

## 2. Build the JAR, build the image, and run the app

Run these one at a time. The Maven commands match the Jenkins stages. The current repository has no Maven test sources, so `No tests to run` in the test stage is expected. Use the HTTP check and a disposable local account to verify the running application.

```powershell
mvn -B dependency:go-offline
mvn -B clean test
mvn -B '-DskipTests' package
Get-Item target/web-scraper-1.0.0.jar
docker build -t webscraper-pro:latest .
docker image inspect --format '{{.Id}}' webscraper-pro:latest
docker compose -p webscraper-pro config --quiet
docker compose -p webscraper-pro up -d --no-build --wait
docker compose -p webscraper-pro ps
docker ps -a
docker images
curl.exe -sS -D - -o NUL http://localhost:8080/
```

Check for two healthy services in `docker compose ps`, the `webscraper-pro:latest` image in `docker images`, and HTTP 200 from the application. Open `http://localhost:8080/` in your browser. Create a local test account and sign in to confirm the application can write to and read from MySQL. Keep test passwords out of screenshots. If `up` fails, run `docker compose -p webscraper-pro logs --tail 100 mysql webscraper` to see the startup errors. [Compose up options](https://docs.docker.com/reference/cli/docker/compose/up/)

If Docker reports a bind error for port 8080 on Windows, retry using a different host port in the same PowerShell window. The existing image and MySQL volume are reused.

```powershell
$env:WEBSCRAPER_PORT = '8082'
docker compose -p webscraper-pro up -d --no-build --wait
docker compose -p webscraper-pro ps
curl.exe -sS -D - -o NUL http://localhost:8082/
```

Open `http://localhost:8082/` after switching ports. Run the shell script below in the same PowerShell window to use the same port.

Run the report's shell script from PowerShell using Git Bash. It builds the same image and reconciles the same Compose project, so you can run it after the manual steps above. The named MySQL volume retains the test account.

```powershell
& 'C:\Program Files\Git\bin\bash.exe' ./build-image.sh
```

## 3. Publish the files on a Git branch

Run these once after reviewing the changes. This creates a `devops-lab` branch for Jenkins to build and leaves the initial-commit revert on `main` in place.

```powershell
git status --short
git switch -c devops-lab
git add -- .dockerignore .gitattributes Dockerfile compose.yaml build-image.sh Jenkinsfile DEVOPS.md
git diff --cached --check
git diff --cached --stat
git commit -m "Add WebScraper Docker and Jenkins configuration"
git push -u origin devops-lab
```

Open the GitHub repository and select `devops-lab` in the branch picker. Jenkins reads the files from that pushed branch.

## 4. Configure and run Jenkins

In Jenkins, go to **New Item**, name the job `WebScraper-Pro`, and select **Pipeline**. In the pipeline settings, use the following values. Select Git credentials in Jenkins if the repository requires authentication. [Jenkins Pipeline from SCM](https://www.jenkins.io/doc/book/pipeline/getting-started/index.html)

| Field | Value |
| --- | --- |
| Definition | Pipeline script from SCM |
| SCM | Git |
| Repository URL | `https://github.com/nithin200413/-WebScraper-Pro.git` |
| Branch Specifier | `*/devops-lab` |
| Script Path | `Jenkinsfile` |

Save, select **Build Now**, and open the build's **Console Output**. A successful build ends with `Finished: SUCCESS` and prints the Docker image ID. Open **Stage View** on the job page to see the six stages. If the job page does not offer Stage View, install **Pipeline: Stage View** under **Manage Jenkins → Plugins**. The pipeline builds and verifies the image. Section 2 starts the app and database on your machine. [Jenkins Stage View plugin](https://plugins.jenkins.io/pipeline-stage-view/)

If `docker.exe` is absent from the Windows agent's `PATH`, this pipeline looks up the `WebScraper Docker` tool in Jenkins. Go to **Manage Jenkins → Tools → Docker installations** and add a tool with that name. Set its home to the directory containing `bin\docker.exe`, and leave **Install automatically** unchecked. To find the home from PowerShell, run `Split-Path (Split-Path (Get-Command docker.exe).Source)`. The Jenkins agent must be able to access that directory and the running Docker engine. [Jenkins Docker tool](https://javadoc.jenkins.io/plugin/docker-commons/org/jenkinsci/plugins/docker/commons/tools/DockerTool.html)

## Screenshot checklist

| PDF section | Capture |
| --- | --- |
| 3.1 Docker commands | PowerShell showing `docker ps -a` and `docker images`, including WebScraper and MySQL. |
| 3.2 Docker Desktop | **Containers** view with the `webscraper-pro` project expanded and both services running. |
| 3.3 Dockerfile | Both build stages and `EXPOSE 8080` in the editor. |
| 3.4 `.dockerignore` | The file open in the editor, with its filename visible. |
| 3.5 Shell script | `build-image.sh` in the editor and the PowerShell output after running it. |
| 3.6 Docker Compose | `compose.yaml` in the editor and `docker compose -p webscraper-pro ps` showing both services healthy. |
| 3.7 Jenkinsfile | The pipeline file with the stages visible. Use a second capture if needed. |
| 3.8 GitHub repository | The `devops-lab` branch and its file listing. |
| 3.9 Jenkins pipeline configuration | The Pipeline definition, SCM, repository URL, branch, and script path before saving. |
| 3.10 Jenkins console output | The image ID and `Finished: SUCCESS`. |
| 3.11 Jenkins pipeline overview | Stage View with all six stages green. |
| WebScraper smoke test | The app in the browser on the configured host port or the signed-in dashboard. |

When finished collecting screenshots, you can stop the containers while retaining your MySQL data with `docker compose -p webscraper-pro stop`.
