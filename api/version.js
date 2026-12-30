module.exports = (_req, res) => {
  res.setHeader("Content-Type", "application/json; charset=utf-8");
  res.setHeader("Cache-Control", "public, s-maxage=60, stale-while-revalidate=300");
  res.status(200).json({
    name: "KYAMZ PTERO GUARD",
    version: "0.5.0-preview",
    channel: "preview",
    installer: "/install"
  });
};
