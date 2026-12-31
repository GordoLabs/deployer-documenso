// Makes the first administrator with Documenso's own code, which has no command for it. These files belong to the version in
// compose.yaml: check them when it changes.
const server = "/app/apps/remix/build/server/hono/packages";
const { prisma } = await import(`${server}/prisma/index.js`);
const { createUser } = await import(`${server}/lib/server-only/user/create-user.js`);
const { hash } = await import("/app/node_modules/@node-rs/bcrypt/index.js");

const { OWNER_NAME: name, OWNER_EMAIL, OWNER_PASSWORD: password } = process.env;
const email = OWNER_EMAIL.trim().toLowerCase();

if (Buffer.byteLength(password) > 72) {
  console.error("The password is longer than the 72 characters that Documenso accepts.");
  process.exit(1);
}

if (await prisma.user.findFirst({ where: { roles: { has: "ADMIN" } }, select: { id: true } })) {
  console.log("there is an administrator already");
} else {
  const known = await prisma.user.findUnique({ where: { email }, select: { id: true } });
  const { id } = known ?? (await createUser({ name, email, password }));
  // The password again: an account that is there without an administrator may be somebody else's.
  await prisma.user.update({ where: { id }, data: { roles: ["USER", "ADMIN"], emailVerified: new Date(), password: await hash(password, 12) } });
  console.log("made the first administrator");
}
process.exit(0);
