# syntax=docker/dockerfile:1.7
# Engineering Co-Pilot · web app image. In AWS the built files go to S3 + CloudFront;
# this image is for local production-like runs, preview environments and e2e tests.

FROM node:22-bookworm-slim AS deps
WORKDIR /web
COPY package.json package-lock.json ./
RUN npm ci --ignore-scripts

FROM deps AS dev
CMD ["npm", "run", "dev", "--", "--host", "0.0.0.0", "--port", "5173"]

FROM deps AS build
ARG VITE_APP_ENV=production
ARG VITE_API_BASE_URL
ARG VITE_PROTOTYPE_ORIGIN
ARG VITE_BUILD_SHA=unknown
ENV VITE_APP_ENV=$VITE_APP_ENV VITE_API_BASE_URL=$VITE_API_BASE_URL \
    VITE_PROTOTYPE_ORIGIN=$VITE_PROTOTYPE_ORIGIN VITE_BUILD_SHA=$VITE_BUILD_SHA
COPY . .
RUN npm run build

FROM nginx:1.27-alpine AS runtime
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /web/dist /usr/share/nginx/html
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s CMD ["wget", "-q", "--spider", "http://127.0.0.1:8080/"]
