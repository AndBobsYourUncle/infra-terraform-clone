# Homelab Atlantis Setup

This setup runs Atlantis in your homelab using Docker Compose.

## Prerequisites

- Docker and Docker Compose installed
- Domain pointing to your homelab (you have `thepages.house`)
- Cloudflare DNS configured
- Port 80 and 443 forwarded from router to your Docker host

## Quick Start

### 1. Configure Environment

```bash
cd homelab
cp .env.example .env
# Edit .env with your values
```

### 2. Configure Your Reverse Proxy

Configure your existing reverse proxy to forward requests to Atlantis on `localhost:4141`.

### 3. Start Atlantis

```bash
docker-compose up -d
```

This starts:
- **Atlantis**: Terraform automation server (on localhost:4141)

### 4. Configure GitHub Webhook

1. Go to your GitHub repo → Settings → Webhooks
2. Add webhook:
   - **URL**: `https://atlantis.thepages.house/events`
   - **Content type**: `application/json`
   - **Secret**: Same value as `WEBHOOK_SECRET` in your `.env`
   - **Events**: "Pull requests" and "Issue comments"

### 5. Test the Setup

1. Create a branch with infrastructure changes
2. Open a PR
3. Atlantis should comment with a plan
4. Comment `atlantis apply` to apply changes

## Configuration Details

### Environment Variables (.env)

```bash
# Required
GITHUB_USER=your-github-username
GITHUB_TOKEN=ghp_your_github_pat
WEBHOOK_SECRET=your-webhook-secret

# AWS Credentials (choose one method)
# Method 1: Environment variables
AWS_ACCESS_KEY_ID=your-key
AWS_SECRET_ACCESS_KEY=your-secret

# Method 2: Mount ~/.aws (uncomment volume in docker-compose.yml)
# Uses your local AWS CLI configuration
```

### Port Forwarding

Configure your router to forward:
- **Port 80** → Docker host port 80 (HTTP for Let's Encrypt)
- **Port 443** → Docker host port 443 (HTTPS for webhooks)

### Cloudflare Configuration

**Important**: Set DNS record to "DNS only" (not proxied) because:
- GitHub webhooks need to reach your homelab directly
- Cloudflare proxy can interfere with webhook delivery
- You still get DNS management benefits

### Security Considerations

1. **Firewall**: Only open ports 80/443
2. **SSL**: Automatic via Let's Encrypt
3. **Network**: Atlantis runs in isolated Docker network
4. **Optional**: Enable basic auth in your reverse proxy for UI access

### AWS Credentials Options

**Option 1: Environment Variables** (in .env)
```bash
AWS_ACCESS_KEY_ID=AKIA...
AWS_SECRET_ACCESS_KEY=...
```

**Option 2: AWS CLI Profile** (recommended)
```bash
# Uncomment this line in docker-compose.yml:
# - ~/.aws:/home/atlantis/.aws:ro
```

**Option 3: IAM Role** (if running on EC2)
```bash
# Remove AWS env vars, let EC2 instance profile handle it
```

## Monitoring

### View Logs
```bash
# All services
docker-compose logs -f

# Just Atlantis
docker-compose logs -f atlantis

```

### Check Status
```bash
docker-compose ps
```

### Access Atlantis UI
Visit: `https://atlantis.thepages.house`

## Troubleshooting

### Common Issues

**Webhook not working:**
- Check Cloudflare DNS is "DNS only" (not proxied)
- Verify port forwarding is correct
- Check webhook secret matches

**SSL certificate issues:**
- Ensure ports 80/443 are accessible from internet
- Check Cloudflare DNS points to correct IP
- Let's Encrypt needs HTTP-01 challenge to work

**Atlantis can't access AWS:**
- Verify AWS credentials in logs
- Test: `docker-compose exec atlantis aws sts get-caller-identity`

**Permission denied errors:**
- Check GitHub token has correct scopes (repo, admin:repo_hook)
- Verify repository allowlist in docker-compose.yml

### Useful Commands

```bash
# Rebuild Atlantis image
docker-compose build atlantis

# Restart services
docker-compose restart

# Update to latest images
docker-compose pull && docker-compose up -d

# Clean up
docker-compose down -v
```

## Backup Strategy

Important data to backup:
- `.env` file (but keep secure!)
- `atlantis-data` volume
- Your Terragrunt configurations (already in git)

```bash
# Backup Atlantis data
docker run --rm -v atlantis_atlantis-data:/data -v $(pwd):/backup alpine tar czf /backup/atlantis-backup.tar.gz /data
```


