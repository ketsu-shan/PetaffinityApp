# Tahiti Studio Website Deployment

This folder contains deployment notes for the static website in `docs/`.

Before ICP filing is complete, use GitHub Pages for App Store Connect URLs. See `GITHUB_PAGES.md`.

Use the Nginx notes below later, after `tahiti-studio.cn` is ready to serve the site.

## Target URLs

- `https://tahiti-studio.cn/`
- `https://tahiti-studio.cn/petaffinity/`
- `https://tahiti-studio.cn/privacy/`
- `https://tahiti-studio.cn/support/`
- Optional: `https://petaffinity.tahiti-studio.cn/` redirects to `/petaffinity/`

## Upload Files

Upload everything inside `docs/` to the server website root, for example:

```bash
/var/www/tahiti-studio.cn
```

The website root should contain:

```text
index.html
styles.css
404.html
robots.txt
sitemap.xml
petaffinity/index.html
privacy/index.html
support/index.html
privacy-policy.html
support.html
```

## Nginx

Use `nginx-tahiti-studio.conf` as a reference. Update these values before enabling it:

- `root /var/www/tahiti-studio.cn;`
- `ssl_certificate /etc/nginx/ssl/tahiti-studio.cn.pem;`
- `ssl_certificate_key /etc/nginx/ssl/tahiti-studio.cn.key;`

Then reload Nginx:

```bash
sudo nginx -t
sudo systemctl reload nginx
```

## HTTPS

Issue certificates for:

- `tahiti-studio.cn`
- `www.tahiti-studio.cn`
- `petaffinity.tahiti-studio.cn`

You can use the cloud provider certificate service or Certbot. After HTTPS works, use HTTPS URLs in App Store Connect.

## ICP Footer

After ICP filing is approved, replace the placeholder footer text in:

- `index.html`
- `petaffinity/index.html`
- `privacy/index.html`
- `support/index.html`

Use the approved ICP number and link it to:

```text
https://beian.miit.gov.cn
```

Example:

```html
<a href="https://beian.miit.gov.cn" rel="nofollow">沪ICP备XXXXXXXX号-1</a>
```

## App Store Connect URLs

Before ICP filing is complete, use these URLs in App Store Connect:

- Privacy Policy URL: `https://ketsu-shan.github.io/PetaffinityApp/privacy/`
- Support URL: `https://ketsu-shan.github.io/PetaffinityApp/support/`
- Marketing URL: `https://ketsu-shan.github.io/PetaffinityApp/`

After ICP filing is complete, you can switch them to:

- Privacy Policy URL: `https://tahiti-studio.cn/privacy/`
- Support URL: `https://tahiti-studio.cn/support/`
- Marketing URL: `https://tahiti-studio.cn/petaffinity/`
