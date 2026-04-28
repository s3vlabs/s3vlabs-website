# s3vlabs.com

The website for S3V Labs LLC.

## Stack

Vanilla HTML + CSS, no build step, no JavaScript. Deployed on Vercel.

## Local preview

```bash
python3 -m http.server 8080
# open http://localhost:8080
```

## Deploy

```bash
vercel --prod
```

## Manual prerequisites

- `hello@s3vlabs.com` is forwarded via Porkbun to the user's Gmail. Configured in the Porkbun control panel.
- DNS is managed in Vercel; Porkbun nameservers point at Vercel.
