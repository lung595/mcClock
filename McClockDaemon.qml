import QtQuick
import qs.Common

// Fetches the clock textures from Mojang once and keeps them under ~/.cache/dms/plugins/mcClock.
// Status goes to the surfaces as the "status" global var: checking, downloading, ready or failed.
Item {
    id: root

    property var pluginService: null
    property string pluginId: "mcClock"

    readonly property string assetDir: Paths.strip(Paths.cache) + "/plugins/mcClock"
    readonly property string status: pluginService?.globalVars[pluginId]?.status ?? "checking"
    readonly property var dl: [Proc.dmsBin, "dl", "--connect-timeout", "5", "--timeout", "30"]

    function setStatus(value) {
        pluginService?.setGlobalVar(pluginId, "status", value);
    }

    function fail(why) {
        console.warn("mcClock:", why);
        setStatus("failed");
    }

    function retry() {
        if (status === "downloading")
            return;
        setStatus("downloading");
        Proc.runCommand(null, dl.concat(["https://piston-meta.mojang.com/mc/game/version_manifest_v2.json"]), (out, code) => {
            if (code !== 0)
                return fail("version manifest download failed");
            let version;
            try {
                const manifest = JSON.parse(out);
                version = manifest.versions.find(v => v.id === manifest.latest.release);
            } catch (e) {
                return fail("version manifest unreadable");
            }
            if (!version?.url)
                return fail("latest release missing from the manifest");
            fetchVersion(version.id, version.url);
        }, 0, 40000, root);
    }

    function fetchVersion(id, url) {
        Proc.runCommand(null, dl.concat([url]), (out, code) => {
            if (code !== 0)
                return fail("version file download failed");
            let client;
            try {
                client = JSON.parse(out).downloads.client;
            } catch (e) {
                return fail("version file unreadable");
            }
            if (!/^https:\/\/[^ ]+$/.test(client?.url ?? "") || !/^[0-9a-f]{40}$/.test(client?.sha1 ?? ""))
                return fail("client jar missing from the version file");
            extract(id, client.url, client.sha1);
        }, 0, 40000, root);
    }

    // Only the clock files leave the jar; the jar is checked against Mojang's sha1, then deleted.
    // The new set replaces the old one in a single rename, so a failure keeps what was there.
    function extract(id, url, sha1) {
        const script = 'set -e; d="$1"; t="$d.$$.part"; trap \'rm -rf "$t"\' EXIT; rm -rf "$t"; mkdir -p "$t"; '
            + '"$0" dl --connect-timeout 5 --timeout 600 -o "$t/client.jar" "$2" >/dev/null; '
            + 'echo "$3  $t/client.jar" | sha1sum -c --status; '
            + 'unzip -q -j "$t/client.jar" "assets/minecraft/textures/item/clock_*.png" "assets/minecraft/models/item/clock_*.json" "assets/minecraft/items/clock.json" -d "$t/out"; '
            + 'test "$(ls "$t"/out/clock_*.png | wc -l)" -eq 64; printf "%s\\n" "$4" > "$t/out/version"; '
            + 'rm -rf "$d"; mv "$t/out" "$d"';
        Proc.runCommand(null, ["sh", "-c", script, Proc.dmsBin, assetDir, url, sha1, id], (out, code) => {
            if (code !== 0)
                return fail("client jar download or extraction failed (exit " + code + ")");
            setStatus("ready");
        }, 0, 660000, root);
    }

    Component.onCompleted: {
        // globalVars outlive a reload; a stale "downloading" would make retry() return early.
        setStatus("checking");
        Proc.runCommand(null, ["sh", "-c", 'test -s "$1/clock_63.png"', "sh", assetDir], (out, code) => {
            if (code === 0)
                setStatus("ready");
            else
                retry();
        }, 0, 5000, root);
    }
}
