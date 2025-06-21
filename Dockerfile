#FROM maven:3.8.4-jdk-11 as build
#WORKDIR /app
#COPY app /app
#RUN mvn clean package


#FROM tomcat:9.0-slim
#COPY flag /flag
#COPY --from=build /app/target/app.war $CATALINA_HOME/webapps
#EXPOSE 8080
#RUN echo "deb http://archive.debian.org/debian stretch stretch-security main contrib non-free" > /etc/apt/sources.list

# Overwrite sources.list
#RUN echo "deb http://archive.debian.org/debian stretch main contrib non-free" > /etc/apt/sources.list
#RUN echo "deb http://archive.debian.org/debian-security stretch/updates main contrib non-free" >> /etc/apt/sources.list

FROM maven:3.8.4-jdk-11 as build
WORKDIR /app
COPY app /app
RUN mvn clean package

FROM tomcat:9.0-slim

COPY flag /flag
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Copy WAR to Tomcat webapps
COPY --from=build /app/target/app.war $CATALINA_HOME/webapps/app.war

# Unpack WAR to /webapps/app so it's ready at container start
RUN mkdir $CATALINA_HOME/webapps/app && \
    cd $CATALINA_HOME/webapps/app && \
    jar -xf ../app.war

# Set APT sources list (if needed)
RUN echo "deb http://archive.debian.org/debian stretch stretch-security main contrib non-free" > /etc/apt/sources.list

EXPOSE 8080
ENTRYPOINT ["/entrypoint.sh"]
