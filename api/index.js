module.exports = (req, res) => {
  res.setHeader("Content-Type", "application/json; charset=utf-8");
  res.setHeader("Cache-Control", "public, s-maxage=60, stale-while-revalidate=300");
  res.status(200).json({
    name: "KYAMZ PTERO GUARD",
    type: "installer-api",
    status: "online",
    version: "0.3.0-compat",
    mode: "validated-cli-compatibility",
    endpoints: {
      install: "/install",
      version: "/api/version",
      status: "/api/status",
      releases: "/api/releases",
      scripts: "/scripts/"
    }
  });
};
