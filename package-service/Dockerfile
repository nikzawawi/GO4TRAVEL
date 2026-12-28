# GO4TRAVEL Package Service (microservice) on Render.
# Build context = the repository root (leave "Root Directory" EMPTY in Render),
# and set "Dockerfile Path" to: package-service/Dockerfile

# ---------- 1) Build: compile the single Java file ----------
FROM eclipse-temurin:11-jdk AS build
WORKDIR /build
COPY package-service/src ./src
RUN mkdir out && javac -encoding UTF-8 -d out $(find src -name '*.java')

# ---------- 2) Run: plain Java, no Tomcat needed ----------
FROM eclipse-temurin:11-jre
WORKDIR /app
COPY --from=build /build/out /app/classes
# MySQL JDBC driver (kept in the repo, see lib/)
COPY lib/mysql-connector-j-8.4.0.jar /app/lib/mysql-connector-j.jar
# Free Render instance = 512 MB RAM and 0.1 CPU
ENV JAVA_TOOL_OPTIONS="-Xmx128m -XX:+UseSerialGC -XX:TieredStopAtLevel=1 -Xss512k"
EXPOSE 10000
CMD ["java", "-cp", "/app/classes:/app/lib/*", "com.go4travel.packageservice.PackageService"]
