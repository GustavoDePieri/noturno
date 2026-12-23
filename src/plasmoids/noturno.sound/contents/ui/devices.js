.pragma library
// "Starship/Matisse HD Audio Controller Analog Stereo" is long; drops the technical ending
function name(device) {
    if (!device) return "";
    const d = device.description || device.name || "";
    return d.replace(/\s+(Analog|Digital|Pro)?\s*(Stereo|Mono|Surround [\d.]+)(\s*\((IEC958|HDMI)[^)]*\))?$/i, "").trim() || d;
}
function icon(device, input) {
    const n = device ? device.name : "";
    if (/webcam|camera/i.test(n)) return "camera-web";
    if (input) return "audio-input-microphone";
    if (/headset|headphone|bluez|arctis|usb/i.test(n)) return "audio-headphones";
    return /hdmi/i.test(n) ? "computer-symbolic" : "audio-speakers";
}
