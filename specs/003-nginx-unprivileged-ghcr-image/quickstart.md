# Quickstart: verify the new base image

```bash
docker manifest inspect ghcr.io/nginx/nginx-unprivileged:1-alpine > /dev/null
docker build -t unnnic-storybook:test .
docker image inspect unnnic-storybook:test --format 'user={{.Config.User}} ports={{.Config.ExposedPorts}}'
docker run --rm -d -p 8080:8080 --name unnnic-storybook-test unnnic-storybook:test
curl -s -o /dev/null -w '%{http_code}\n' http://localhost:8080/   # expect 200
docker stop unnnic-storybook-test
```
