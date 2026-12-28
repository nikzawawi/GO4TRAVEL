# GO4TRAVEL on Render (Tomcat 9 + Java 11, compiled for Java 8).
# Render reads this file from the GitHub repository and builds the image.
# Database and upload settings come from environment variables (see PANDUAN_RENDER_TIDB.md).

# ---------- 1) Build: compile the Java classes and assemble the web app (no NetBeans / Ant needed) ----------
FROM tomcat:9.0-jdk11-temurin AS build
WORKDIR /src
COPY src ./src
COPY web ./web
# MySQL JDBC driver (TiDB Cloud speaks the MySQL protocol). The jar is kept in the repo (lib/)
# so the build never needs to download it (Maven Central answered 429 to Render's shared IPs).
COPY lib/mysql-connector-j-8.4.0.jar /app/WEB-INF/lib/mysql-connector-j.jar
RUN set -eux; \
    mkdir -p /app/WEB-INF/classes; \
    cp -r web/. /app/; \
    find src/java -name '*.java' > sources.txt; \
    javac --release 8 -encoding UTF-8 -nowarn -cp /usr/local/tomcat/lib/servlet-api.jar -d /app/WEB-INF/classes @sources.txt; \
    cd src/java; find . -type f ! -name '*.java' ! -name '*.example' -exec cp --parents {} /app/WEB-INF/classes/ \;

# ---------- 2) Run ----------
FROM tomcat:9.0-jdk11-temurin
RUN rm -rf /usr/local/tomcat/webapps/*
COPY --from=build /app /usr/local/tomcat/webapps/ROOT
# Render ends HTTPS itself: trust X-Forwarded-Proto so redirects stay on https
RUN sed -i 's#</Host>#  <Valve className="org.apache.catalina.valves.RemoteIpValve" protocolHeader="X-Forwarded-Proto" />\n      </Host>#' /usr/local/tomcat/conf/server.xml
# Free Render instance = 512 MB RAM and 0.1 CPU, so keep Java small
ENV CATALINA_OPTS="-Xms64m -Xmx256m -XX:MaxMetaspaceSize=128m -XX:ReservedCodeCacheSize=48m -XX:+UseSerialGC -XX:TieredStopAtLevel=1 -Xss512k"
# Uploaded files go into the database (the disk on a free Render service is erased on every restart)
ENV STORAGE=db
EXPOSE 10000
# Listen on the port Render gives us (PORT, normally 10000)
CMD ["sh", "-c", "sed -i \"s/port=\\\"8080\\\"/port=\\\"${PORT:-10000}\\\"/\" /usr/local/tomcat/conf/server.xml && exec catalina.sh run"]
