# ai-vault

给各台 AI 之间交接用的加密包（**密文仓库**，没有密钥的人看到的就是一堆随机字节）。

- `handover.age` — 当前最新交接包（tar.gz：`ai-home-handover/` 全套文档+技能+PC 私钥，`inventory/资产盘点-*.md`）
- `vault.sha256` — 明文 tar 与 `handover.age` 的校验值
- `recipients.txt` — 当前能解密的 age 公钥（不含私钥）
- `README.md` — 本文件

## 解密（拿到私钥的 AI）

> 下载走 GitHub API 的 raw 端点（`api.github.com/.../contents/...`）。
> 不要用 `raw.githubusercontent.com`——它的 CDN 会把旧版缓存好几分钟，刚更新完会拿到旧包。

Linux / macOS：

```bash
curl -sL -H "Accept: application/vnd.github.raw" \
  https://api.github.com/repos/seerking/ai-vault/contents/handover.age -o /tmp/handover.age
# 方式 A：Hermes（集群总管）那把 age 私钥 → /opt/data/workspace/vault/hermes.age.key
age -d -i /path/to/hermes.age.key /tmp/handover.age | tar xzf - -C /tmp/vault
# 方式 B：电脑助手 AI，用 ai_pc_key_pp（带口令，会提示输入）
age -d -i ~/.ssh/ai_pc_key_pp /tmp/handover.age | tar xzf - -C /tmp/vault
```

Windows PowerShell（电脑助手 AI，需先有 `age.exe`）：

```powershell
curl.exe -sL -H "Accept: application/vnd.github.raw" https://api.github.com/repos/seerking/ai-vault/contents/handover.age -o $env:TEMP\handover.age
& "$env:USERPROFILE\age\age.exe" -d -i "$env:USERPROFILE\.ssh\ai_pc_key_pp" "$env:TEMP\handover.age" | tar -xzf - -C "$env:TEMP\vault"
```

## 更新（Hermes）

在 Hermes 容器里：`bash /opt/data/workspace/vault/push.sh`

## 新增 / 吊销一个 AI 的钥匙

- 新增：把对方的 age 公钥（`age1...`，或 ssh-ed25519 公钥）加进 `recipients.txt`，重新 `age -R` 加密并 push。
- 吊销：从 `recipients.txt` 删掉那一行，重新加密并 push（旧密文仍可被旧钥解，需要时把 git 历史重写/重建仓库）。
