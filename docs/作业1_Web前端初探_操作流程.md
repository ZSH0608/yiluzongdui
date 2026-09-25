# 作业1 · Web前端初探 —— 详细操作流程

> 目标网站：**https://www.badmintoncn.com/**（中羽在线）
> 工具：Chrome 浏览器 + F12 开发者工具
> 提交：`作业1(学号_姓名).zip`（文档 + 插件压缩包）

---

## 一、作业要求回顾

1. 调研网页的不同请求方式，**至少包括 GET、POST**，写出/截图请求及响应数据包
2. 使用 **jQuery** 触发某一事件，写出**至少 3 条语句**，截图响应前后不同状态
3. 完成一个浏览器插件（功能不限），文档中写明功能及代码
4. 提交文档

---

## 二、准备工作

1. 打开 Chrome，访问 `https://www.badmintoncn.com/`
2. 按 `F12`（或 `右键 → 检查`）打开开发者工具
3. 切换到 **Network（网络）** 面板
4. 勾选 **Preserve log（保留日志）**，方便切换页面后查看历史请求
5. 建议先清空日志：点击 🚫 图标

> 提示：中羽在线首页是门户，其论坛在 `bbs.badmintoncn.com`（Discuz! 系统），装备库、报价、球星等子站均可作为抓包对象。

---

## 三、第 1 步：抓取 GET 请求

GET 请求特征：参数拼接在 URL 的 `?` 后面（Query String），用于**获取数据**。

### 操作流程

1. 保持 Network 面板打开，刷新首页 `https://www.badmintoncn.com/`
2. 在 Network 列表顶部，用 **类型筛选器** 点击 `Fetch/XHR` 或 `Doc`，观察请求
3. **点击任意一条新闻/文章链接**，跳转后查看该页面的 `Doc` 请求

### 典型 GET 请求识别

| 操作 | 预期 GET 请求 |
|------|---------------|
| 打开首页 | `GET https://www.badmintoncn.com/` |
| 点击某篇新闻 | `GET https://www.badmintoncn.com/article-XXXXX-1.html` |
| 使用站内搜索 | `GET .../search.php?q=林丹` 或 `...?mod=search&keyword=...` |
| 打开装备库列表 | `GET .../equipment/...`（带分页参数 `page=2`） |

### 截图与记录要点（针对一个 GET 请求）

点击某个请求，依次截图以下四个标签页：

1. **Headers（标头）→ General**：`Request URL`、`Request Method: GET`、`Status Code: 200`
2. **Headers → Query String Parameters**：URL 中 `?` 后的键值对（如 `q=林丹`、`page=1`）
3. **Response（响应）**：服务器返回的数据包内容（HTML/JSON）
4. **Headers → Response Headers**：`Content-Type`、`Server` 等

> 若使用搜索功能，GET 请求最能体现"参数驱动数据"——把关键词、页码等参数完整截图即可拿满分。

---

## 四、第 2 步：抓取 POST 请求

POST 请求特征：参数放在**请求体（Form Data / Payload）**中，URL 不带可见参数，用于**提交数据**。

### 操作流程（以登录为例，最典型）

1. 访问论坛登录页 `http://bbs.badmintoncn.com/member.php?mod=logging&action=login`
2. 在 Network 面板清空日志
3. 输入测试账号密码，点击**登录**按钮
4. 在 Network 列表中查找 `Method` 为 **POST** 的请求（通常是 `member.php` 或 `login.php`）

### 典型 POST 请求识别

| 操作 | 预期 POST 请求 |
|------|---------------|
| 登录 | `POST .../member.php?mod=logging&action=login&loginsubmit=yes` |
| 论坛发帖/回帖 | `POST .../forum.php?mod=post&action=newthread` 或 `...&action=reply` |
| 收藏/点赞 | `POST .../home.php?mod=spacecp&ac=favorite` |
| 站内搜索（部分站点用 POST） | `POST .../search.php` |

### 截图与记录要点（针对 POST 请求）

1. **Headers → General**：确认 `Request Method: POST`
2. **Headers → Form Data**（重点！）：截取请求体里的表单字段，如 `username=xxx`、`password=xxx`、`loginsubmit=yes`
3. **Response**：登录后的跳转页或返回 JSON（如 `{"status":"success"}`）
4. **Response Headers**：`Set-Cookie`（登录态）等

> 安全提醒：截图时**给自己的密码打码**，文档中写"此处为测试密码"即可，避免泄露真实账号。

---

## 五、第 3 步：用 jQuery 触发事件（≥3 条语句）

### 关键点：确认 jQuery 是否已加载

在 Console 中先执行：

```javascript
window.jQuery ? console.log('jQuery 已加载, 版本', jQuery.fn.jquery)
              : console.log('未加载 jQuery');
```

> ⚠️ 注意：Chrome DevTools 控制台里的 `$` 默认是 `document.querySelector` 的别名，**不是 jQuery 的 `$`**。
> 若页面已加载 jQuery，应使用 `jQuery(...)` 或先执行 `var $ = window.jQuery;` 再使用 `$`。
> 中羽在线论坛（Discuz!）通常自带 jQuery，门户首页也引入了 jQuery。

### 推荐语句（任选 ≥3 条，逐条执行并截图前后对比）

**语句 1：改变首页标题文字（text）**
```javascript
jQuery('h1, .title, .news_title').first().text('【被jQuery修改】中羽在线欢迎你');
```

**语句 2：触发一次"点击"事件（click）**
```javascript
// 触发首页导航栏第一个链接的点击（触发事件）
jQuery('a').first().trigger('click');
```

**语句 3：改变元素样式（css）**
```javascript
jQuery('body').css('background-color', '#f0f8ff');
jQuery('a').css('color', 'red');
```

**语句 4：隐藏/显示元素（hide/show）**
```javascript
jQuery('img').first().hide();      // 截图后再 show 回来
jQuery('img').first().show();
```

**语句 5：触发鼠标悬停事件（mouseover）**
```javascript
jQuery('.menu a, .nav a').first().trigger('mouseover');
```

**语句 6：修改属性（attr）**
```javascript
jQuery('img').first().attr('title', 'jQuery 已修改此图片');
```

### 截图要求

每条语句执行**前、后**各截一张图，形成"响应前后不同状态"的对比：

1. 执行前：该元素原始状态截图
2. 执行后：该元素被 jQuery 改变/触发后的截图

在文档中按"语句 + 前图 + 后图"排列即可。

---

## 六、文档整理格式建议

```
作业1（学号_姓名）
├── 文档
│   └── 作业1_Web前端初探.docx / .md
│       一、GET 请求（截图+说明）
│       二、POST 请求（截图+说明）
│       三、jQuery 触发事件（≥3条语句，前后对比截图）
│       四、浏览器插件（功能说明+代码）
└── 插件
    └── my-extension.zip（manifest.json + 源码）
```

---

## 七、常见问题（FAQ）

- **Q：找不到 POST 请求？** 登录、发帖、搜索、点赞这类"提交操作"才会产生 POST；单纯刷新/点击链接都是 GET。
- **Q：`$` 报错 `not a function`？** 说明用了 DevTools 原生 `$`，改用 `jQuery(...)` 或先 `var $ = window.jQuery;`。
- **Q：jQuery 未加载？** 换到论坛页面 `bbs.badmintoncn.com`（Discuz 一定带 jQuery），或在 Console 手动注入 jQuery。
- **Q：响应数据包太大？** 用 Network 面板的 `Response` 标签只截前几十行即可，重点是"有请求头+响应内容"。
