# 镜像源基线：dev: docs/nas/nas-image-build-deploy.md「构建源与镜像源基线」
ARG ALPINE_MIRROR=mirrors.aliyun.com
ARG NPM_REGISTRY=https://registry.npmmirror.com

FROM node:lts-alpine
ARG ALPINE_MIRROR
ARG NPM_REGISTRY

RUN sed -i "s|dl-cdn.alpinelinux.org|${ALPINE_MIRROR}|g" /etc/apk/repositories \
    && apk add --no-cache tini

ENV NODE_ENV=production \
    NPM_CONFIG_REGISTRY=${NPM_REGISTRY}

RUN --mount=type=cache,target=/root/.npm \
    npm install -g pnpm@9 --registry="${NPM_REGISTRY}"

USER node

WORKDIR /app

COPY --chown=node:node . ./

# --prod 模式下 husky 不会被安装，prepare 脚本会因找不到 husky 而失败，
# 故显式跳过生命周期脚本；本项目生产运行也不依赖任何 postinstall 步骤。
RUN --mount=type=cache,target=/home/node/.local/share/pnpm,uid=1000,gid=1000 \
    pnpm install --frozen-lockfile --prod --ignore-scripts --registry="${NPM_REGISTRY}"

EXPOSE 3000

CMD [ "/sbin/tini", "--", "node", "app.js" ]