# 🐴 Trotter

A Strava-style ride tracker for horses and their riders. This is Checkpoint 7, the final release: kudos, phone layouts, accessibility, and dark mode checked on every page, and demo data with real photos, on top of search (Checkpoint 6), horses with their own profiles and workload (Checkpoint 5), ride pages, editing, and photos (Checkpoint 4), logging rides on a map (Checkpoint 3), accounts, profiles, and settings (Checkpoint 2), and the landing page and feed (Checkpoint 1).

**Live site:** https://trotter-app.com

## Features

- **Landing page** (`/`) introducing Trotter, with the three most recent rides.
- **Log a Ride** (`/activities/new`, logged-in riders): click the map to draw the route, with Undo last point and Clear route, and a live distance readout; plus title, description, start time, and duration in hours, minutes, and seconds.
- **Distance, pace, and speed**: the distance is calculated from the route (haversine formula) when the ride is saved; pace (time per mile or km) and speed (mph or km/h) follow the rider's units.
- **Feed** (`/activities`) of every ride, newest first, with its distance, time, pace, speed, and a map framed around its route. The map code is Turbo-safe: it cleans up on page changes, so Back and Forward never leave a broken or doubled map.
- **Ride pages** (`/activities/:id`): a large map you can pan and zoom, the ride's stats and description, and a gallery of its photos (click one for the full-size version).
- **Photos**: up to 10 per ride (JPEG, PNG, WebP, or iPhone HEIC, 20 MB each), added when logging or editing a ride. Active Storage keeps them on the server's disk, and libvips resizes them and converts them to WebP so HEIC photos display in any browser. Feed cards show the first few.
- **Edit Ride** (`/activities/:id/edit`): change any detail, redraw the route, add photos, or check photos to remove them. **Delete Ride** (on the ride page and Edit Ride) asks first and deletes the ride's photos too.
- **Owner-only changes**: editing and deleting look the ride up through the logged-in rider, so anyone else gets "not found" and never sees Edit or Delete.
- **Horses** (`/horses/new`, `/horses/:id/edit`): add, edit, and delete your horses, each with a name, breed, color, birth year, notes, and a photo (HEIC works too). Deleting a horse keeps its rides; they just no longer list a horse. Only the owner can edit or delete a horse; anyone else gets "not found".
- **Choose a horse** when logging or editing a ride. Only your own horses are offered (and accepted). The feed and ride pages show which horse was ridden.
- **Horse profiles** (`/horses/:id`): the horse's details and photo, its workload this week, this month, and all time (rides, distance, and time), a chart of distance per week for the last eight weeks, and its rides. Rider profiles list each rider's horses, and your own profile has an Add a horse card.
- **Search** (`/search`, everyone): filter rides by keyword (title or description), rider, horse, distance (in your units), date range, and whether they have photos, sorted newest, oldest, longest, or fastest. It's a GET form, so every search has a shareable URL like `/search?q=foothills&min_distance=1&sort=longest`. An empty search shows a prompt with example searches instead of every ride, and results come 10 per page with Previous and Next links. Each filter is an Active Record scope on `Activity`, chained together in `ActivitySearch`, with values passed as bound parameters (never pasted into SQL). Each result shows a small SVG outline of its route instead of a full map, so a page of results loads quickly.
- **Kudos**: give kudos (a like) to another rider's ride from the feed, a profile, or the ride page, and click again to take it back. The button updates in place with a Turbo Stream (and still works without JavaScript). Each ride shows its count, and the ride page lists who gave kudos. You can't give kudos to your own ride or give the same ride kudos twice (a unique index backs this up), and a counter cache keeps the feed to one query for every count.
- **Phones, accessibility, and dark mode**: every page fits a 320-pixel-wide phone screen. The header wraps onto two rows instead of pushing the page sideways, and form fields stack. Pages declare their language and have a "Skip to main content" link, one main heading, labels on every field, alt text on every image, and `aria-current` on the header link for the page you're on. Notices are announced to screen readers. In dark mode the map tiles are dimmed too. `test/system/responsive_test.rb` loads every page at phone size in light and dark mode and checks all of this.
- **Admin** (`/admin/users`, admins only): see every rider with their ride count, open a rider to delete any of their rides or their whole account (with their photos, horses, and kudos), and delete any ride from its page. Every delete asks first. Admin accounts can't be deleted there, so an admin can't delete themselves by accident. Everyone else gets "not found" for every admin page. Signing up never makes an admin; see *Making an admin* below.
- **Accounts** (`/registration/new`, `/session/new`): sign up, log in, and log out with a username and password (bcrypt via `has_secure_password`; 10 login attempts per 3 minutes).
- **Rider profiles** (`/users/:username`) with each rider's total rides, distance, and time, and their rides.
- **Settings** (`/settings`): light, dark, or system appearance; miles or kilometers; change password (logs out your other devices); log out; delete your account and rides (needs your password).
- **Shared header and footer** on every page. Logged-out visitors see Log in and Sign up; riders see Log a Ride, their avatar, and a Settings gear.

## Tech stack

| | |
|---|---|
| Language / framework | Ruby 3.3.14, Ruby on Rails 8.1 |
| Database | SQLite |
| Frontend | ERB views, Hotwire (Turbo and Stimulus), import maps, Tailwind CSS 4 |
| Photos | Active Storage on the server's disk, resized to WebP with libvips (`image_processing`) |
| Maps | Leaflet 1.9.4 (from unpkg, with Subresource Integrity hashes) and OpenStreetMap tiles |
| Web server | Puma behind nginx (HTTPS via Let's Encrypt and certbot) |
| Hosting | AWS EC2, Ubuntu 24.04 |

## Running it locally

**Step 1: install these tools first.**

| Tool | Ubuntu / Debian | macOS |
|---|---|---|
| Ruby 3.3 or newer | [rbenv and ruby-build from git](https://github.com/rbenv/rbenv#basic-git-checkout), then `rbenv install 3.3.14` (Ubuntu's packaged Ruby and ruby-build are too old) | `brew install rbenv ruby-build`, then `rbenv install 3.3.14` |
| C compiler and make | `sudo apt install build-essential libyaml-dev libssl-dev libffi-dev` | `xcode-select --install` |
| libvips, for ride photos (`./start.sh` installs it if it can) | `sudo apt install libvips42t64 libheif-plugin-libde265` | `brew install vips` |
| Google Chrome (browser tests only) | from google.com/chrome | from google.com/chrome |

**Step 2: run it.**

```bash
git clone https://github.com/lquainta/trotter.git
cd trotter
./start.sh
```

`start.sh` checks the tools above, installs the Ruby gems, creates the SQLite database with demo data: three sample riders, their horses, a dozen rides with real photos, and some kudos (log in as `demo`, `bluegrass_belle`, or `rotten_row`, all with the password `password123`), builds the CSS, and starts the app at **http://localhost:3000**. It's safe to run again. Use `./start.sh --port 4000` for another port.

For development with automatic CSS rebuilding, use `bin/dev` instead.

## Tests

```bash
bin/rails test          # model, helper, and controller tests
bin/rails test:system   # browser tests in headless Chrome
bin/rails test:all      # both

bin/rubocop             # code style
bin/brakeman            # security scan
```

GitHub Actions runs all of these on every push and pull request (`.github/workflows/ci.yml`).

## Deploying to AWS EC2

The `deploy/` folder holds everything for an Ubuntu 24.04 instance (the security group needs ports 22, 80 and 443 open):

| File | What it does |
|---|---|
| `deploy/setup-ec2.sh` | One-time server setup, run on the server with sudo: Ruby (via rbenv), nginx, `/opt/trotter`, and the systemd service |
| `deploy/trotter.service` | The systemd unit that starts Trotter on boot and restarts it if it crashes |
| `deploy/nginx-trotter.conf`, `deploy/nginx-trotter-proxy.conf` | nginx forwards ports 80/443 to Puma on port 3000 |
| `deploy/deploy.sh` | Run from your laptop: tests, copies the code with rsync, installs gems, migrates, loads the sample riders and rides, restarts, and checks `/api/health` |

### From a brand-new EC2 instance

These steps take a new, empty instance to a running Trotter using only the scripts in `deploy/`:

1. **Launch an instance** in the EC2 console: Ubuntu Server 24.04 LTS, t2.micro, a 16 GB gp3 root volume (8 GB fills up once Ruby, gems, swap, and photos are on it), your key pair, and a security group allowing SSH (22), HTTP (80), and HTTPS (443). Turn on stop protection so the public IP doesn't change.
2. **Point the domain at it**: in Namecheap, set the `@` and `www` A records for trotter-app.com to the instance's public IP. Skip this step, and `--https` below, to use the bare IP over HTTP.
3. **Set up the server** once, as described below. `setup-ec2.sh` installs the system packages (including libvips for photos), adds 2 GB of swap, compiles Ruby, creates `/opt/trotter` and a secret key, installs the systemd service and nginx, gets the HTTPS certificate, and opens the firewall.
4. **Deploy** from your laptop with `deploy/deploy.sh`. The first deploy creates the database and loads the demo data (riders, horses, rides with photos, and kudos).
5. **Check it**: open `http://<PUBLIC-IP>/` or https://trotter-app.com, then run `sudo reboot` on the server and confirm the site comes back by itself.

**One-time server setup** (compiling Ruby takes 20-30 minutes on a t2.micro):

```bash
scp -i landonquaintance-cs408.pem -r deploy ubuntu@<PUBLIC-IP>:~
ssh -i landonquaintance-cs408.pem ubuntu@<PUBLIC-IP>
sudo bash deploy/setup-ec2.sh --https   # --https: Let's Encrypt for trotter-app.com (DNS must point at the server)
```

**Deploy** (from your laptop, every time you want the server to have your latest code):

```bash
./deploy/deploy.sh -h <PUBLIC-IP> -i landonquaintance-cs408.pem
```

The site is then at `http://<PUBLIC-IP>/` and https://trotter-app.com. The database and uploaded ride photos live in `/opt/trotter/storage` on the server and are never overwritten by a deploy. The public IP changes if the instance is *stopped*, so keep EC2 stop protection on (reboots are fine).

### Making an admin

There's no admin password to share or leak: an existing account is made an admin from the command line. Locally:

```bash
bin/rails "trotter:make_admin[landon]"     # remove_admin takes it away again
```

On the server:

```bash
cd /opt/trotter && set -a && . /etc/trotter.env && set +a && RAILS_ENV=production bin/rails "trotter:make_admin[landon]"
```

The Admin link then appears in that rider's header.

### Everyday commands (on the server)

| Task | Command |
|---|---|
| Status / logs | `systemctl status trotter` / `journalctl -u trotter -f` |
| Restart | `sudo systemctl restart trotter` |
| Health check | `curl http://localhost/api/health` |
| Rails console | `cd /opt/trotter && set -a && . /etc/trotter.env && set +a && RAILS_ENV=production bin/rails console` |

## Credits

- Demo photos: Wikimedia Commons, public domain, CC0, and CC BY-SA 2.0. Each photo's author and license are listed in [`db/seeds/photos/CREDITS.md`](db/seeds/photos/CREDITS.md).
- Tab icon: horse face from [Noto Emoji](https://github.com/googlefonts/noto-emoji) (Apache 2.0).
