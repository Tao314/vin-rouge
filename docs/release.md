# 发布流程（vin-rouge）

> 来源：工作手册第五节“部署固定化”。每次发布只发版本号、变更点、更新命令、验证项、回滚方法。

## 上线步骤

1. **确认版本**：版本号、commit、变更说明三者一致（`APP_VERSION`、README 顶部、版本演变条目）。
2. **生产备份**：进管理页“系统备份”，点“立即备份”，再下载一份备份文件存到本地。
3. **拉取指定版本**：VPS 上 `git pull origin main`，确认 head 是要发的 commit。
4. **重启**：跑更新命令里的 `bash install.sh`，服务自动重启。
5. **健康检查**：`curl -s http://127.0.0.1:9000/api/version`，看版本号是新版本；再打开首页确认能进。
6. **失败回滚**：`git` 回到上一个 commit + 重启，数据库不动（备份在手里，数据丢了再用管理页恢复）。
7. **记录结果**：版本号、上线时间、检查结果记下来。

## VPS 更新命令模板（root 一行执行）

```bash
cd /opt/vin-rouge && git pull origin main && bash install.sh && sleep 2 && curl -s http://127.0.0.1:9000/api/version
```

如果 VPS 上还装着旧的 `vin-rouge-backup.timer`（v2.10.0 的脚本做法，已废弃），先停掉它，不然新旧两套备份会重复跑：

```bash
systemctl disable --now vin-rouge-backup.timer
```

## 发布批次门槛（缺一项不上线）

- 批次清单：包含哪些任务 / commit
- 每项任务已验收
- 任务间依赖已确认
- 测试结果
- 版本备注
- 备份已做
- 健康检查项
- 回滚方案

失败时优先回滚整个批次；能安全拆分时才允许部分回滚。
