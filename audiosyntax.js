const NovaAudioSource = {
  defaults: { sampleRate: 48000, channels: 2, volume: 1.0, loop: false },
  defineSource(name, uri, options = {}) {
    const config = { ...this.defaults, ...options };
    return {
      syntax: `@audio.${name}`,
      source: uri,
      format: uri.split(".").pop().toLowerCase(),
      sampleRate: config.sampleRate,
      channels: config.channels,
      gain: Math.max(0, Math.min(config.volume, 2.0)),
      loop: Boolean(config.loop),
      syncToMotion: (motionNode) => ({
        bind: `@audio.${name} -> ${motionNode.syntax}`,
        offsetMs: config.offset || 0
      })
    };
  }
};
const ambientTrack = NovaAudioSource.defineSource("synthPad", "assets/pad.wav", { loop: true, volume: 0.85 });
