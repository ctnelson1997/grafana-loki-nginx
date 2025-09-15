# Nginx/Loki

This Docker image runs **Grafana's Loki** behind **Nginx** using basic authentication and HTTPS. This is useful when Loki needs to be hosted on a network whose traffic cannot be trusted. If Loki is hosted on a secure and trusted network, consider using these services independently given its overhead.

---

## Setup Nginx/Loki

To run this container, you'll need two things...
 1. A username and password for basic authentication.
 2. A self-signed certificate and private key.

### Setup Username/Password

Your username and password can be [any valid username/password combination subject to RFC 7235](https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/Authentication).

### Setup Self-Signed Certificate and Private Key

You can generate the self-signed certificate and private key using the following command...

```bash
openssl req -x509 -nodes -newkey rsa:2048 -days 3650 \
	-keyout your.key -out your.crt \
	-subj "/CN=localhost" \
	-addext "subjectAltName=DNS:localhost,IP:127.0.0.1,IP:0.0.0.0,DNS:host.docker.internal"
```

**Note:** On some terminals, such as Git Bash, you'll have to escape `/CN=localhost` as `//CN=localhost`.

This will create `your.crt` and `your.key` files. Mount these into your Nginx/Loki container as described in the instructions above.

---

## Running Nginx/Loki

To run Nginx/Loki, execute the following command, replacing the environment variables and key/cert locations with your chosen settings...

```bash
docker run -d -e LOKI_AUTH_USER=admin -e LOKI_AUTH_PASSWORD=supersecret --name=loki -p 8443:8443 -v ${PWD}/your.crt:/etc/nginx/ssl/server.crt:ro -v ${PWD}/your.key:/etc/nginx/ssl/server.key:ro ctnelson1997/loki-nginx
```

To check if Loki is up and responding over HTTPS, use the following cURL command:

```bash
curl -u admin:supersecret -k "https://localhost:8443/loki/api/v1/labels"
```

## Using Nginx/Loki

To use Nginx/Loki with Grafana, specify the following settings when adding it as a data source...
 - **Connection URL:** `https://host.docker.internal:8443` (may be `localhost` instead of `host.docker.internal`)
 - **Authentication Method:** Basic authentication
   - **User**: Your specified `LOKI_AUTH_USER`
   - **Password**: Your specified `LOKI_AUTH_PASSWORD`
 - **TLS Settings**: Check "Add self-signed certificate."
   - Add the contents of the `your.crt`

You should recieve a message of "Data source successfully connected.". Congrats, you are now hosting Loki over HTTPS using basic auth!