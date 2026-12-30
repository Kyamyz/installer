module.exports = (_req, res) => {
  res.setHeader("Content-Type", "application/json; charset=utf-8");
  res.setHeader("Cache-Control", "no-store");
  res.status(200).json({
    status: "online",
    service: "installer-api",
    platform: "vercel",
    timestamp: new Date().toISOString()
  });
};
