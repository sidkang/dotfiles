# Mac Studio (level5) external cache; no-op on other hosts or when Annex is unmounted.
set -l _host (string lower -- (string split -m1 . -- $hostname)[1])
if test "$_host" = level5; and test -d /Volumes/Annex/cache
    set -gx HOMEBREW_CACHE /Volumes/Annex/cache/homebrew
    set -gx UV_CACHE_DIR /Volumes/Annex/cache/uv
    set -gx MISE_CACHE_DIR /Volumes/Annex/cache/mise
    set -gx GOCACHE /Volumes/Annex/cache/go/build
    set -gx GOMODCACHE /Volumes/Annex/cache/go/mod
    set -gx npm_config_cache /Volumes/Annex/cache/npm
    set -gx BUN_INSTALL_CACHE_DIR /Volumes/Annex/cache/bun
    set -gx PIP_CACHE_DIR /Volumes/Annex/cache/pip
    set -gx HF_HOME /Volumes/Annex/cache/huggingface
end
