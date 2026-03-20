# 巡检报告邮件自动化工具

一个基于 Streamlit 的轻量级邮件工具，用来把 PDF 巡检报告自动整理成邮件内容，并一键发送给客户。

项目适合内部售后、交付、巡检场景。核心流程是：上传 PDF -> 提取报告文本 -> AI 生成关键信息和巡检总结 -> 人工确认 -> 发送邮件。

## 功能特性

- 支持上传一个或多个 PDF 巡检报告
- 使用 AI 自动提取客户名称、产品名称、巡检时间、数量、客户邮箱和巡检总结
- 支持在页面中直接编辑邮件标题、正文和各产品总结
- 支持 SMTP 发信配置，可切换不同邮件服务商
- 支持中文姓名自动生成 `@chaitin.com` 邮箱地址
- 本地保存发件配置和最近发送记录

## 界面说明

- 左侧边栏：配置发件邮箱、SMTP 服务器、端口、显示名称和抄送邮箱
- 主区域：上传 PDF、检查 AI 提取结果、编辑邮件内容并发送
- 收件人邮箱输入框：支持输入邮箱地址，也支持输入中文姓名

示例：

- `舒磊` -> `lei.shu@chaitin.com`
- `汪丹丹` -> `dandan.wang@chaitin.com`
- `舒磊, 汪丹丹, test@example.com` -> `lei.shu@chaitin.com, dandan.wang@chaitin.com, test@example.com`

## 快速开始

### 1. 安装依赖

```bash
./install.sh
```

如果你更习惯手动安装，也可以使用：

```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

### 2. 配置 AI Key

复制 `.env.example` 为 `.env`，然后填写你的 AI Key：

```bash
cp .env.example .env
```

`.env` 示例：

```env
AI_API_TYPE=zhipuai
AI_API_KEY=your_api_key_here
```

### 3. 启动项目

```bash
./start.sh
```

或者直接运行：

```bash
venv/bin/python -m streamlit run app.py --server.headless true
```

启动后访问：

`http://localhost:8501`

## SMTP 配置说明

发邮件前，需要在页面左侧填写：

- 发件人邮箱
- SMTP 授权码
- 显示名称
- SMTP 服务器
- SMTP 端口
- 抄送邮箱（可选）

常见配置示例：

| 服务商 | SMTP 服务器 | 端口 |
|--------|-------------|------|
| 阿里云企业邮箱 | `smtpdm.aliyun.com` | `465` |
| QQ 邮箱 | `smtp.qq.com` | `465` |

注意：

- 这里填写的是邮箱授权码，不是网页登录密码
- 发件人邮箱和 SMTP 登录账号应保持一致
- 如果目标邮箱收不到邮件，请同时检查垃圾箱、SPF、DKIM、DMARC 和服务商投递策略

## 项目结构

```text
.
├── app.py
├── install.sh
├── start.sh
├── requirements.txt
├── .env.example
├── data/
│   └── .gitkeep
├── 巡检报告邮件自动化工具.app/
└── 邮件发送排查说明.md
```

## 技术栈

- Python 3
- Streamlit
- PyMuPDF
- ZhipuAI SDK
- SMTP
- pypinyin

## 说明

- 本仓库默认不提交真实邮箱配置、发送记录和 `.env`
- `data/config.json` 与 `data/history.json` 属于本地运行数据，不会被 Git 跟踪
- 如果你准备对外发布，建议再补充截图、版本记录和使用演示
