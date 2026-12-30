module.exports = (_req, res) => {
  res.setHeader("Content-Type", "application/json; charset=utf-8");
  res.setHeader("Cache-Control", "public, s-maxage=300, stale-while-revalidate=600");
  res.status(200).json({
    latest: "0.2.0-preview",
    releases: [{
      version: "0.2.0-preview",
      channel: "preview",
      status: "available",
      notes: "Vercel API distribution bootstrap for the modular Bash installer."
    }]
  });
};
