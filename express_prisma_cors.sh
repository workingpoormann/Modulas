
################################################


npm init -y
npm install typescript tsx @types/node --save-dev
npx tsc --init

npm install prisma @types/node @types/better-sqlite3 -D
npm install @prisma/client @prisma/adapter-better-sqlite3 dotenv

cat <<'EOF' > tsconfig.json
{
  "compilerOptions": {
    "module": "ESNext",
    "moduleResolution": "bundler",
    "target": "ES2023",
    "strict": true,
    "esModuleInterop": true,
    "ignoreDeprecations": "6.0"
  }
}
EOF


cat <<EOF > package.json
{
  "type": "module"
}
EOF



################################################


npx prisma init --datasource-provider sqlite --output ../generated/prisma

cat <<'EOF' > .env
DATABASE_URL="file:./dev.db"
EOF



################################################

cat <<'EOF' > prisma.config.ts
import "dotenv/config";
import { defineConfig } from "prisma/config";

export default defineConfig({
  schema: "prisma/schema.prisma",
  migrations: {
    path: "prisma/migrations",
  },
  datasource: {
    url: process.env["DATABASE_URL"],
  },
});
EOF


################################################


npx prisma migrate dev --name init
npx prisma generate

echo "** lib/prisma.ts"
mkdir lib

cat <<'EOF' > lib/prisma.ts
import "dotenv/config";
import { PrismaBetterSqlite3 } from "@prisma/adapter-better-sqlite3";
import { PrismaClient } from "../generated/prisma/client";

const connectionString = `${process.env.DATABASE_URL}`;

const adapter = new PrismaBetterSqlite3({ url: connectionString });
const prisma = new PrismaClient({ adapter });

export { prisma };
EOF



################################################


npm install express @types/express cors @types/cors

cat <<'EOF' > script.ts
import express from "express";
import cors from "cors";
import prisma from "./lib/prisma";

const app = express();

app.use(express.json());
app.use(cors());

app.get("/", (req, res) => {
  console.log("hoge");
});

const PORT = 3001;
app.listen(PORT, () => {
  console.log(`Server on PORTing ... ${PORT}`);
});
EOF




################################################


npx tsx script.ts
