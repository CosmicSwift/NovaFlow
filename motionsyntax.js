const NovaMotionBlue = {
  theme: { primary: "#007BFF", accent: "#00E5FF", glow: "rgba(0, 123, 255, 0.5)" },
  defineSyntax(name, config) {
    return {
      syntax: `@motion.${name}`,
      color: this.theme.primary,
      highlight: this.theme.accent,
      duration: config.duration || 400,
      easing: config.easing || "cubic-bezier(0.25, 1, 0.5, 1)",
      keyframes: config.frames.map((frame, index) => ({
        step: index,
        transform: frame.transform,
        borderColor: this.theme.accent,
        boxShadow: `0 0 12px ${this.theme.glow}`
      }))
    };
  }
};
const blueSlide = NovaMotionBlue.defineSyntax("blueWave", { duration: 600, frames: [{ transform: "translateX(0)" }, { transform: "translateX(40px)" }] });
console.log(JSON.stringify(blueSlide, null, 2));
