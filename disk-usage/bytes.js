.pragma library

// 1536000000 -> "1.4 GB" (powers of 1024, as df -h).
function bytes(n) {
    const units = ["B", "KB", "MB", "GB", "TB", "PB"];
    let i = 0;
    while (n >= 1024 && i < units.length - 1) {
        n /= 1024;
        i++;
    }
    return (i > 0 && n < 10 ? n.toFixed(1) : Math.round(n)) + " " + units[i];
}
