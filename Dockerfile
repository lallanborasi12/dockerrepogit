# --- 1. डिपेंडेंसी स्टेज (Dependencies Stage) ---
FROM node:20-alpine AS deps
RUN apk add --no-cache libc6-compat
WORKDIR /app

# केवल पैकेज फाइल्स कॉपी करें ताकि कैशिंग का फायदा मिले
COPY package*.json ./
RUN npm ci

# --- 2. बिल्ड स्टेज (Build Stage) ---
FROM node:20-alpine AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .

# Next.js ऐप को प्रोडक्शन के लिए बिल्ड करें
RUN npm run build

# --- 3. रनर स्टेज (Runner Stage - फाइनल छोटी इमेज) ---
FROM node:20-alpine AS runner
WORKDIR /app

ENV NODE_ENV=production

# सुरक्षा के लिए एक नॉन-रूट यूजर बनाएं
RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

# केवल ज़रूरी फ़ाइलें कॉपी करें (बिल्ड आउटपुट और निर्भरताएं)
COPY --from=builder /app/public ./public
COPY --from=builder --chown=nextjs:nodejs /app/.next ./.next
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/package.json ./package.json

USER nextjs

EXPOSE 3000

ENV PORT=3000
ENV HOSTNAME="0.0.0.0"

CMD ["npm", "start"]
