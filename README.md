# Documenso for the GordoLabs Deployer

What the [GordoLabs Deployer](https://github.com/GordoLabs/gordolabs-deployer) needs to set up
[Documenso](https://github.com/documenso/documenso), the open source way to send documents for signature. In the Deployer, choose
**Products**, then **Documenso**.

This repository is not made or endorsed by Documenso. It holds no Documenso code: the server downloads the image that Documenso
publishes, version 2.23.1.

## What you get

- Documenso and its PostgreSQL database on one server. Documents are kept in the database, unless you choose otherwise.
- A first administrator, with the email address and password you enter.
- A certificate that signs the documents, made on your server. It vouches for itself: readers such as Adobe Acrobat can tell that a
  signed document was not changed, but they show its issuer as unknown.
- No usage statistics sent to Documenso.

**Email is required.** People get the documents they have to sign by email.

**Accounts.** Nobody needs one to sign. Name your email domains during setup, and anybody with an address there can create an account.
Name none, and an administrator adds people in Documenso, under **Admin**.

**Single sign-on** works with OpenID Connect, beside passwords. People without an account get one only if their address is at one of
the domains you named. Microsoft Entra and Okta do not say whether an address is verified, so for them it is taken as it is.
Documenso's sign-in portal for separate organisations needs an Enterprise license; this does not.

**Database and documents elsewhere.** Documenso can use a PostgreSQL database that is not on its server, and keep the documents in S3
storage. The Deployer asks during setup, and can move the database later. Documents can go to S3 storage later too: those from before
stay in the database and go on working. They can't come back from there.

## Keep a backup

Everything is in `/var/lib/deployer/documenso` on the server. `secrets.env` opens the certificate and the encrypted parts of the
database, so a backup without it is not complete. If you chose a database or S3 storage elsewhere, back those up too.

## Moving to a new version of Documenso

Servers run what `main` holds when they update, and Documenso changes its database on the way, with no way back. So before you merge:

1. Read [the release notes](https://github.com/documenso/documenso/releases).
2. Change the version and digest in [`compose.yaml`](compose.yaml), and the version above.
3. Check that [`setup/owner.mjs`](setup/owner.mjs) still finds the files it imports from the image.
4. Deploy it to a new server, and update an existing one. Do the same with a database and S3 storage elsewhere.
   On each: sign in, send a document, sign it.

## License

[Apache 2.0](LICENSE) for the files here. Documenso itself is under the
[AGPL 3.0](https://github.com/documenso/documenso/blob/main/LICENSE), with some parts under its own commercial license.
