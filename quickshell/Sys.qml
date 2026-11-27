pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// CPU and memory usage in percent, read from /proc every 2 seconds.
Singleton {
    id: root

    property int cpu: 0
    property int mem: 0
    property var lastCpu: null

    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            const f = text().split("\n")[0].trim().split(/\s+/).slice(1).map(Number);
            const idle = f[3] + f[4];
            const total = f.reduce((a, b) => a + b, 0);
            if (root.lastCpu) {
                const dt = total - root.lastCpu.total;
                if (dt > 0) root.cpu = Math.round(100 * (1 - (idle - root.lastCpu.idle) / dt));
            }
            root.lastCpu = { idle, total };
        }
    }

    FileView {
        id: meminfo
        path: "/proc/meminfo"
        onLoaded: {
            const get = k => Number(text().match(new RegExp("^" + k + ":\\s+(\\d+)", "m"))?.[1] ?? 0);
            const total = get("MemTotal");
            if (total > 0) root.mem = Math.round(100 * (1 - get("MemAvailable") / total));
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: {
            stat.reload();
            meminfo.reload();
        }
    }
}
