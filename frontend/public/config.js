// ===== 运行时动态配置 =====
// 由 Docker entrypoint.sh 在 Nginx 启动前根据 API_BASE_URL 环境变量生成
// 不要手动修改这个文件！改 Sealos 前端应用的 API_BASE_URL 环境变量即可
window.__API_BASE_URL__ = "__API_BASE_URL__";
