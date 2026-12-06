#import "template.typ": *

// 主题色
#let theme-color = rgb("#1f4e79")
#let icon = icon.with(fill: theme-color)

#let fa-award = icon("icons/fa-award.svg")
#let fa-building-columns = icon("icons/fa-building-columns.svg")
#let fa-code = icon("icons/fa-code.svg")
#let fa-envelope = icon("icons/fa-envelope.svg")
#let fa-github = icon("icons/fa-github.svg")
#let fa-graduation-cap = icon("icons/fa-graduation-cap.svg")
#let fa-phone = icon("icons/fa-phone.svg")
#let fa-wrench = icon("icons/fa-wrench.svg")


#let ti(name) = box(baseline: 0.06em, image("icons/si-" + name + ".svg", height: 0.8em))
#let t(name, label) = [#ti(name)#h(0.22em)#label]

#let prose(body) = block(inset: (left: 2em), body)

#let techline(body) = block({
  set text(fill: rgb("#8a8a8a"), size: 0.85em)
  set par(justify: false)
  body
})

// 照片可选：默认无照片（居中）；编译时传 --input photo=profile.jpg 即启用照片模式
#let photo = sys.inputs.at("photo", default: "profile.jpg")

#show: resume.with(
  size: 9.2pt,
  theme-color: theme-color,
  margin: (top: 0.9cm, bottom: 0.8cm, left: 1.6cm, right: 1.6cm),
  photograph: photo,
  photograph-width: if photo == "" { 0em } else { 8em },
  gutter-width: if photo == "" { 0em } else { 1.6em },
  header-center: photo == "",
)[
  = 张忠波

  #info(
    color: theme-color,
    (icon: fa-phone, content: "13355215411"),
    (
      icon: fa-envelope,
      content: "zizimiku@outlook.com",
      link: "mailto:zizimiku@outlook.com",
    ),
  )
  #info(
    color: theme-color,
    (
      icon: fa-github,
      content: "github.com/userzbb",
      link: "https://github.com/userzbb",
    ),
    (icon: fa-building-columns, content: "男 · 2004.11 · 湖北武汉"),
  )
][
  求职意向：运维工程师 / DevOps / SRE。

通信工程本科应届生，专注 Linux 与云原生方向。熟悉 Kubernetes、Helm 与 Ansible，能独立完成环境初始化、应用交付和监控告警；日常在自建 Homelab 上验证方案，习惯用日志与指标定位问题。
]

== #fa-graduation-cap 教育背景

#sidebar(with-line: true, side-width: 14%)[
  2023.09

  2027.06
][
  济南大学 · 信息科学与工程学院 · 通信工程 · 本科（在读）\
  加权平均分 94.23/100 · 专业前 20% · CET-4 549 · CET-6 473\
  主修：通信原理、信号与系统、数字信号处理、数据通信与计算机网络、电磁场与电磁波
]


== #fa-building-columns 校园经历

#item(
  [ *信息科学与工程学院 技术部* ],
  [],
  date[ 2023.09 – 至今 ],
)

#item(
  [ *外网接入校内 ChatUJN* ],
  [ #text(fill: rgb("#8a8a8a"), size: 0.85em)[#link("https://github.com/userzbb/UJN_LLM_WebUI_API")[github.com/userzbb/UJN_LLM_WebUI_API]] ],
  date[ 2026.09 ],
)

#techline[ Python · Playwright · LiteLLM · WebVPN · Open WebUI ]

- 接口封装：ChatUJN 仅可经校园 WebVPN 访问；以 Playwright 完成登录并自动提取 Cookie 与 JWT，封装为本机代理，校外可直接调用。
- 协议适配：以 LiteLLM 将 Chat Completions 转为 OpenAI / Anthropic / Responses 三类接口，支持流式输出与工具调用，Claude Code、Codex 无需改动即可接入。

#item(
  [ *图书管理系统测试* ],
  [ #text(fill: rgb("#8a8a8a"), size: 0.85em)[#link("https://github.com/userzbb/UJN_lib_scaper")[github.com/userzbb/UJN_lib_scaper]] ],
  date[ 2026.03 ],
)

#techline[ Python · Playwright · mitmproxy · ddddocr · SQLite ]

- 协议逆向：以 Playwright 走通登录、mitmproxy 抓包，还原 AES-128-CBC 与 HMAC-SHA256 签名；浏览器方案单机并发不足 10，改为 requests 会话复用与 64 线程。
- 稳定性：ddddocr 离线识别验证码；以 SQLite 记录已测项与状态，区分验证码错误与密码错误，支持中断续跑；429 触发指数退避。

== #fa-code 项目经历

#item(
  [ *K3s + GitOps 三层投票应用交付平台* ],
  [ #text(fill: rgb("#8a8a8a"), size: 0.85em)[#link("https://github.com/userzbb/devops-delivery-platform")[github.com/userzbb/devops-delivery-platform]] ],
  date[ 2026.12 – 至今 ],
)

#techline[ Docker · K3s · Helm · Ansible · GitLab CI · Trivy · Argo CD · Redis · PostgreSQL · Traefik ]

把三层投票应用交付到自建 K3s：Git 为唯一事实源，发布、回滚与漂移收敛走同一条链路。

- 声明式交付：五个组件手写 YAML 时，改一次镜像版本需改多处；以一份 Helm chart 参数化，版本收敛为单值，发布与回滚都按 revision 走。
- 环境一致性：三台 Ubuntu Server 手工初始化易漂移；以 Ansible 统一初始化并安装 K3s，重复执行 changed=0，重建环境不依赖记忆。
- 发布权限边界：CI 直接 kubectl 会把集群凭证散落在流水线里；改为 CI 只做校验、扫描与版本回写，Argo CD 从 Git 同步，回滚只需 revert 一个 commit。

#item(
  [ *K3s 可观测性与告警自愈平台* ],
  [ #text(fill: rgb("#8a8a8a"), size: 0.85em)[#link("https://github.com/userzbb/observability-platform")[github.com/userzbb/observability-platform]] ],
  date[ 2026.12 – 至今 ],
)

#techline[ Prometheus · Alertmanager · Grafana · Flux CD · Python · Flask · Shell · K3s ]

给同一套 K3s 补上监控、告警与有限自愈：指标可见、告警分级、常见故障自动处理。

- 指标体系：上线后缺少统一监控；以 Prometheus 采集节点与业务指标，在 Grafana 呈现资源水位、重启次数与投票量。
- 告警质量：告警易漏报或刷屏；配置 9 条规则，以 for 抑制抖动、按 severity 分级，并压制同实例重复告警。
- 投递可靠性：下游失败若被记为已发送会造成漏报；网关仅在推送成功后写缓存，失败返回 502 交由 Alertmanager 重投。
- 自愈边界：自动重启有状态服务风险高；脚本仅处理白名单内的无状态服务，重启前后各校验一次，失败自动 undo。

== #fa-wrench 专业技能

#set par(justify: false)

#t("linux", [Linux])（#t("ubuntu", [Ubuntu]) / #t("fedora", [Fedora]) / #t("archlinux", [Arch]) / #t("nixos", [NixOS])） · #t("gnubash", [Shell]) · #t("neovim", [Neovim]) · #t("vim", [Vim]) · #t("postgresql", [PostgreSQL]) · #t("go", [Go]) · #t("python", [Python（Flask / uv）]) · #t("rust", [Rust]) · #t("docker", [Docker]) · #t("kubernetes", [Kubernetes]) · #t("k3s", [K3s]) · #t("helm", [Helm]) · #t("ansible", [Ansible]) · #t("terraform", [Terraform]) · #t("gitlab", [GitLab CI]) · #t("trivy", [Trivy]) · #t("argo", [Argo CD]) · #t("flux", [Flux CD]) · #t("prometheus", [Prometheus]) · Alertmanager · #t("grafana", [Grafana]) · Node Exporter · #t("vite", [Vite]) · #t("nginx", [Nginx]) · #t("git", [Git])
