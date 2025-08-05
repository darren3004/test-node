# FROM node

# WORKDIR /usr/src/app

# COPY package*.json ./

# RUN npm config set strict-ssl false && npm install

# COPY . .

# EXPOSE 4000

# CMD ["npm", "start"]


# FROM node:18-slim

# # 1. Create working directory
# WORKDIR /usr/src/app

# COPY package*.json ./

# # 2. Copy your custom certificate into the image
# COPY corp-cert.crt /usr/local/share/ca-certificates/corp-cert.crt

# # Configure npm to use the certificate
# # Use `npm config set` to set the cafile for all npm commands
# # RUN npm config set cafile /usr/src/app/corp-cert.crt

# # Also, configure git to use the certificate, in case npm needs it
# # RUN npm config set git-cert-file /usr/src/app/corp-cert.crt

# # 3. Install CA tools, add your cert to system-wide trust store
# RUN apt-get update && \
#     apt-get install -y ca-certificates && \
#     update-ca-certificates

# # Configure NPM to trust the certificate
# # Use `npm config set` to add a list of CAs, including the new one
# RUN npm config set cafile /usr/local/share/ca-certificates/corp-cert.crt

# # # 4. Tell Node/NPM to trust this cert (env var only works in Node ≥ v7.3.0)
# ENV NODE_EXTRA_CA_CERTS=/usr/local/share/ca-certificates/corp-cert.crt

# # # NEW: Configure NPM to trust the certificate
# # RUN npm config set cafile /usr/local/share/ca-certificates/corp-cert.crt

# # 5. Copy dependencies and install
# COPY package*.json ./
# RUN npm install

# # 6. Copy the rest of your code
# COPY . .

# EXPOSE 4000

# CMD ["npm", "start"]


FROM node:18-slim

RUN mkdir /usr/src/app

# 1. Create working directory
WORKDIR /usr/src/app


ENV PATH /usr/src/app/node_modules/.bin:$PATH

# 2. Add system cert first and update CA store
COPY corp-cert.crt /usr/local/share/ca-certificates/corp-cert.crt
RUN apt-get update && \
    apt-get install -y ca-certificates && \
    update-ca-certificates

# 3. Configure npm to trust the custom cert (before npm install)
RUN npm config set cafile /usr/local/share/ca-certificates/corp-cert.crt
RUN npm config set strict-ssl false

# 4. Set environment variable so Node.js trusts the cert
ENV NODE_EXTRA_CA_CERTS=/usr/local/share/ca-certificates/corp-cert.crt

# 5. Copy package files and install dependencies
COPY package*.json /usr/src/app
RUN npm install

# 6. Copy the rest of the app code
COPY . /usr/src/app

EXPOSE 4000

CMD ["npm", "start"]