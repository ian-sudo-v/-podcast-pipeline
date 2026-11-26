# podcast-pipeline

> **GitHub 分享版**：已移除本机 `config.json`，并把 SKILL.md / README.md 中的个人路径与账号名替换为占位符。首次使用请先把 `config.example.json` 复制为 `config.json`，按本机环境填写后再调用。

豆包 AI 播客 → 花生竖屏视频 → Gemini 文案与封面 → 剪映粗剪 → **小红书 / 抖音 / 快手 / TikTok** 定时发布。
一条提示词跑完一期内容并分发四平台。

## 前置条件（缺一不可）

| 依赖 | 说明 |
|---|---|
| DeepSeek Harness | 安装本技能（也可只给 ego-browser 用，但剪映那步需要本机） |
| ego-browser | 浏览器自动化，需 ≥ 0.6.1；首次使用前在每个站点完成登录 |
| 剪映专业版 5.9 | 粗剪与导出 |
| Python 3.12 + faster-whisper | 语音转写，需下载 small 模型 |
| ffmpeg | 音频转换、成片校验、兜底渲染 |
| 四个输出目录 | 播客 / 视频 / 封面 / 粗剪 |

账号：豆包、花生（建议会员，才能去品牌水印）、Google（Gemini + Docs）、小红书创作平台、抖音创作者中心、快手创作者服务平台、TikTok Studio。
**这些登录态是本地的，不能随技能一起分享**，接收方必须自己登录一次。

网络需分流：豆包/花生/小红书/抖音/快手走直连，Google 系与 TikTok 走代理。

## 安装

**方式 A：双击 `install.cmd`**（推荐，自动绕过 PowerShell 脚本执行策略）

**方式 B：命令行**

```powershell
# 装到用户级（所有项目可用）
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1

# 装到当前项目专用
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1 -Scope Project
```

> 如果报"在此系统上禁止运行脚本"，就是执行策略限制，用上面带 `-ExecutionPolicy Bypass` 的命令即可，不用改系统设置。

**方式 C：手工**

```powershell
Copy-Item -Recurse .\podcast-pipeline "$env:USERPROFILE\.agents\skills\podcast-pipeline"
Copy-Item "$env:USERPROFILE\.agents\skills\podcast-pipeline\config.example.json" `
          "$env:USERPROFILE\.agents\skills\podcast-pipeline\config.json"
```

### 装完还要配目录

脚本会**自己创建**技能目录、生成 `config.json`，并且装完立刻体检四个素材目录。
素材目录默认是 `<你的AI播客根目录>\{豆包,花生,封面,粗剪}`，对方机器上不一定有，两种处理：

```powershell
# a) 改配置指向自己的目录
notepad "$env:USERPROFILE\.agents\skills\podcast-pipeline\config.json"

# b) 或按当前配置直接创建
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1 -CreateDirs
```

只检查不改动：`.\install.ps1 -CheckDirs`

## 调用

```
/podcast-pipeline 菠菜焯水多久比较合适？口感和营养一起说清楚
```

或直接说：「用 podcast-pipeline 跑一期：番茄生吃还是加热吃？」

可选覆盖：正文后追加一句，例如「封面换一张」「成片控制在 2 分 40 秒」「发布改到明天 12 点」。

## 配置项

见 `config.example.json`，重点是四个目录、whisper 模型路径、ffmpeg 路径、剪映可执行文件候选列表。

## 注意事项

- 第 1 步豆包需要**国内直连**（境外 IP 会触发 region-ban），Google 系需要代理，二者需分流。
- 第 4 步会占用剪映窗口和鼠标；执行期间最好别操作电脑，否则会走 ffmpeg 兜底。
- 各站点改版后选择器可能失效，`SKILL.md` 的「已知坑」一节记录了当前可用的识别方式。
