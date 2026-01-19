# stage 1 - Building the React app using NodeJs
FROM node:21 AS builder

WORKDIR /appreact

COPY package.json package-lock.json /appreact/

RUN npm install

COPY . .

RUN npm run build 

# stage2 - Serving the build with nginx (lightweight image)

FROM nginx:alpine AS production

COPY --from=builder /appreact/build  usr/share/nginx/html

EXPOSE 3000

CMD [ "nginx","-g","daemon off;" ]