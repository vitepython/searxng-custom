FROM docker.io/searxng/searxng:latest

# settings.yml is read from $__SEARXNG_CONFIG_PATH (/etc/searxng). The upstream
# entrypoint only generates one from its template when the file is ABSENT, so a
# baked file is authoritative.
#
# NOTE: because we bake the file, the entrypoint's secret_key randomisation
# never runs. SearXNG refuses to boot while secret_key is the 'ultrasecretkey'
# placeholder, so SEARXNG_SECRET MUST be supplied at runtime. See README.
COPY settings.yml /etc/searxng/settings.yml
COPY limiter.toml /etc/searxng/limiter.toml

# The entrypoint expects searxng:searxng ownership and warns (and chowns)
# otherwise. Setting it at build time keeps the runtime warning-free.
USER root
RUN chown searxng:searxng /etc/searxng/settings.yml /etc/searxng/limiter.toml \
    && chmod 644 /etc/searxng/settings.yml /etc/searxng/limiter.toml
USER searxng
