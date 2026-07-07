echo "Cleaning up..."
rm -rf mastodon_source
rm -rf tmp
mkdir tmp
echo "Fetching the mastodon source online..."
git clone -b v4.6.3 --single-branch --depth=1 https://github.com/mastodon/mastodon.git mastodon_source
echo "Patching mastodon source..."
sh ./patch.sh
echo "Setup done!"

