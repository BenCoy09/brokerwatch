FROM ubuntu:22.04

RUN apt-get update && apt-get install -y \
    build-essential cmake libssl-dev libcjson-dev git ca-certificates python3 python3-pip python3-venv \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt
RUN git clone https://github.com/eclipse-mosquitto/mosquitto.git mosq-2.0.11 \
    && cd mosq-2.0.11 && git checkout v2.0.11 && make binary -j2
RUN git clone https://github.com/eclipse-mosquitto/mosquitto.git mosq-2.0.12 \
    && cd mosq-2.0.12 && git checkout v2.0.12 && make binary -j2

RUN /opt/mosq-2.0.11/apps/mosquitto_passwd/mosquitto_passwd -b -c /opt/mosq-2.0.11/weak_passwd.txt admin admin
RUN printf "listener 1884\nallow_anonymous true\n" > /opt/mosq-2.0.11/demo-vuln.conf
RUN printf "listener 1888\nallow_anonymous false\npassword_file /opt/mosq-2.0.11/weak_passwd.txt\n" > /opt/mosq-2.0.11/demo-weakcreds.conf

RUN /opt/mosq-2.0.12/apps/mosquitto_passwd/mosquitto_passwd -b -c /opt/mosq-2.0.12/strong_passwd.txt svc_7f3a 'xQ9#mK2vL!pR8zT4'
RUN printf "listener 1885\nallow_anonymous false\npassword_file /opt/mosq-2.0.12/strong_passwd.txt\n" > /opt/mosq-2.0.12/demo-patched.conf
RUN printf "listener 1889\nallow_anonymous false\npassword_file /opt/mosq-2.0.12/strong_passwd.txt\n" > /opt/mosq-2.0.12/demo-strongcreds.conf

WORKDIR /app
COPY . /app
RUN pip3 install --break-system-packages -r requirements.txt

RUN chmod +x /app/docker-entrypoint.sh
EXPOSE 10000
CMD ["/app/docker-entrypoint.sh"]
