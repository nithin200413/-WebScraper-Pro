# Run WebScraper Pro on Windows

Use Windows PowerShell. Start Docker Desktop with Linux containers before running the commands. The lab uses JDK 17 or later, Maven, and Git for Windows. Jenkins runs on port `8081`, and WebScraper is published on port `8082` because port `8080` is already in use on the lab PC.

## 1. Get the lab branch

Run this in the folder where you want a fresh copy.

```powershell
git clone --branch devops-lab https://github.com/nithin200413/-WebScraper-Pro.git WebScraper-Pro
Set-Location -LiteralPath .\WebScraper-Pro
```

If you already have a copy, open PowerShell in the repository and run these instead.

```powershell
git switch devops-lab
git pull --ff-only origin devops-lab
```

## 2. Check the tools and build the JAR

Run one command at a time and resolve any failure before continuing. `docker version` should display both Client and Server. Maven will report `No tests to run` because this project has no automated test sources.

```powershell
git --version
mvn -v
docker version
docker compose version

mvn -B dependency:go-offline
mvn -B clean test
mvn -B '-DskipTests' package
Get-Item target/web-scraper-1.0.0.jar
```

## 3. Build the image and start WebScraper

Keep the same PowerShell window so `WEBSCRAPER_PORT` stays set.

```powershell
$env:WEBSCRAPER_PORT = '8082'
docker build -t webscraper-pro:latest .
docker image inspect --format '{{.Id}}' webscraper-pro:latest
docker compose -p webscraper-pro config --quiet
docker compose -p webscraper-pro up -d --no-build --wait
docker compose -p webscraper-pro ps
docker ps -a
docker images
curl.exe --fail -sS -D - -o NUL http://127.0.0.1:8082/
```

Expect two healthy services, `webscraper` and `mysql`, and HTTP `200`. Open [WebScraper Pro](http://127.0.0.1:8082/) in your browser.

To demonstrate the build script for the report, run it in the same window. It builds the image and starts the same Compose project.

```powershell
& 'C:\Program Files\Git\bin\bash.exe' ./build-image.sh
```

## 4. Run the Jenkins pipeline

Sign in to [local Jenkins](http://localhost:8081/) and open **WebScraper-Pro**. If the job is absent, create a **Pipeline** job and use these settings.

| Field | Value |
| --- | --- |
| Definition | `Pipeline script from SCM` |
| SCM | `Git` |
| Repository URL | `https://github.com/nithin200413/-WebScraper-Pro.git` |
| Branch Specifier | `*/devops-lab` |
| Script Path | `Jenkinsfile` |

If `docker.exe` is missing from the Windows agent's `PATH`, run this command on the agent to find the Docker installation root.

```powershell
Split-Path (Split-Path (Get-Command docker.exe).Source)
```

In **Manage Jenkins → Tools → Docker installations**, set up `WebScraper Docker` with that root and leave **Install automatically** unchecked. This tool is already configured on the lab PC.

Click **Build Now**. In **Console Output**, check for the Docker image ID and `Finished: SUCCESS`. Open **Pipeline Overview** for all six stages and **Artifacts** for the JAR. See the [screenshot checklist](DEVOPS.md#screenshot-checklist) for what to capture.

## 5. Show logs or stop the app

```powershell
docker compose -p webscraper-pro logs --tail 100 mysql webscraper
```

After capturing your evidence, you can stop the containers and retain the MySQL data.

```powershell
docker compose -p webscraper-pro stop
```
