// Very basic + minimal Web Audio API setup
// Creates an AudioContext on first user gesture and plays a short test tone.

let audioCtx;

function getAudioContext() {
  if (!audioCtx) {
    const AudioContext = window.AudioContext || window.webkitAudioContext;
    audioCtx = new AudioContext();
  }
  return audioCtx;
}

async function ensureRunning(ctx) {
  if (ctx.state !== "running") await ctx.resume();
}

function playTestTone() {
  const ctx = getAudioContext();

  ensureRunning(ctx).then(() => {
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();

    osc.type = "sine";
    osc.frequency.value = 440;

    // avoid clicks
    const now = ctx.currentTime;
    gain.gain.setValueAtTime(0, now);
    gain.gain.linearRampToValueAtTime(0.2, now + 0.01);
    gain.gain.linearRampToValueAtTime(0, now + 0.2);

    osc.connect(gain);
    gain.connect(ctx.destination);

    osc.start(now);
    osc.stop(now + 0.22);
  });
}

// Minimal: click anywhere to start audio and play a tone (required by browser autoplay policies)
window.addEventListener("pointerdown", playTestTone, { once: true });
