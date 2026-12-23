.pragma library
// "Artist - Song (Official Video)" by "ArtistVEVO" becomes "Song" by "Artist"
function key(t) { return t.toLowerCase().replace(/[\s.,'"&_\-–—]/g, ""); }

function clean(title, channel) {
    const official = /\s*[\(\[][^\)\]]*\b(official|oficial|lyrics?|letra|visualizer|audio|áudio|clipe|videoclipe|music video)\b[^\)\]]*[\)\]]/gi;
    let t = title.replace(/\s+-\s+YouTube$/, "");
    const marked = t.search(official) >= 0;
    t = t.replace(official, "").trim() || t;
    const c = channel.replace(/\s*-\s*Topic$/, "").replace(/\s*VEVO$/i, "").trim();
    const p = t.match(/^(.+?)\s+[-–—]\s+(.+)$/);
    if (p) {
        const a = key(p[1]), b = key(c);
        // split only when the first part really is the artist
        if (marked || (b && (a.includes(b) || b.includes(a)))) return { song: p[2].trim(), artist: p[1].trim() };
    }
    return { song: t, artist: c };
}
