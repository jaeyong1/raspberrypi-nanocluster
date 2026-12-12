// Mermaid renderer compatible with MkDocs Material instant navigation.
// `document$` emits whenever Material replaces the page content.
function renderNanoClusterMermaid() {
  if (typeof mermaid === "undefined") return;

  mermaid.initialize({
    startOnLoad: false,
    securityLevel: "loose",
    theme: "neutral"
  });

  mermaid.run({
    querySelector: ".mermaid"
  }).catch((error) => {
    console.error("Mermaid rendering failed:", error);
  });
}

if (typeof document$ !== "undefined") {
  document$.subscribe(() => {
    renderNanoClusterMermaid();
  });
} else {
  document.addEventListener("DOMContentLoaded", () => {
    renderNanoClusterMermaid();
  });
}
