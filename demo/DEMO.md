# SQL Injection Lab 演示流程

网址（漏洞版和修复版是同一个）：http://www.seed-server.com:8080/index.html

所有终端命令都在 `Labsetup-arm` 文件夹下运行。

| 账号 | 密码 |
|---|---|
| Alice | seedalice |
| Boby | seedboby |

---

## 0. 演示前准备（上台前 5 分钟）

1. 打开 Docker Desktop，确认两个容器都在运行：`docker ps`
2. 确认终端已经 `cd` 到 `Labsetup-arm`，然后恢复数据并切到漏洞版：
   ```
   ./demo/reset_db.sh && ./demo/switch.sh vuln
   ```
3. 提前打开这些窗口：
   - 浏览器：打开登录页
   - VS Code：后面讲代码时用（见第 3 部分）

---

## 第 1 部分：攻击漏洞版

### Task 2.1：不用密码登录 Admin（网页）
- USERNAME：admin' ; -- 
- PASSWORD：留空
- 点 Login

**结果：** 进入 Admin 页面，能看到所有员工的工资、SSN 等信息。

### Task 2.2：用命令行攻击
在终端运行：
```
curl -G "http://www.seed-server.com:8080/unsafe_home.php" \
  --data-urlencode "username=admin' ; -- " \
  --data-urlencode "Password=seedalice" | w3m -T text/html -dump

```
（为了beautify返回的html页面，我在后面加了“ | w3m -T text/html -dump”，运行此命令需要先brew install w3m）

**结果：** 返回的 HTML 里有全体员工的数据。


### Task 2.3：附加第二条 SQL 语句（会失败）
- USERNAME：alice'; DELETE FROM credential WHERE name='Ted'; #
- PASSWORD：留空

**结果：** 页面显示 SQL 语法错误，Alice 的数据没有被删除。

### Task 3.1：修改自己的工资
1. 用 Alice / seedalice 登录，记下她的工资：**20000**
2. 点 Edit Profile
3. NickName 填：', salary=99999 WHERE name='Alice'#
4. 其他输入框不用管，Password 留空，点 Save

**结果：** 回到主页，Alice 的工资变成了 **999999**。

### Task 3.2：修改老板 Boby 的工资
1. 还是 Alice 的账号，点 Edit Profile
2. NickName 填：', salary=1 WHERE name='Boby'#
3. 点 Save

**结果：** Alice 的主页看不到别人的工资。可以用 Task 2.1 的方法以 Admin 身份登录，看到 Boby 的工资变成了 **1**。

### Task 3.3：修改 Boby 的密码
1. 还是 Alice 的账号，点 Edit Profile
2. NickName 填：', password='5514ae81cf9b1af3b5719d9446f062e2b1f0ca9d' WHERE name='Boby'#
3. 点 Save，然后点 Logout
4. 用 **Boby / stupid** 登录

**结果：** 登录成功，攻击者用自己设的密码进入了 Boby 的账号。

---

## 过渡：切换到修复版

在终端运行：
```
./demo/reset_db.sh && ./demo/switch.sh fixed
```
讲解：现在把 4 个 PHP 文件换成了 prepared statement 版本。数据库也恢复成了初始数据，方便对比。

---

## 第 2 部分：攻击修复版

把同样的攻击再做一遍：

| 攻击 | 漏洞版 | 修复版 |
|---|---|---|
| 2.1 用户名填 `admin' #` | 进入 Admin 页面 | 显示 "The account information your provide does not exist." |
| 2.2 用 curl 攻击 | 返回全体数据 | 返回同样的错误提示 |
| 3.1 改自己的工资 | 工资变成 999999 | 工资仍然是 20000，那串注入字符被原样存成了 Nickname |
| 3.2 改 Boby 的工资 | 工资变成 1 | 不变 |
| 3.3 改 Boby 的密码 | 用 stupid 能登录 | 用 stupid **登录失败**，用 seedboby **仍然能登录** |


### 证明正常功能没坏
1. 用 Alice / seedalice 登录，能正常进入

---

## 第 3 部分：讲解修复代码（这部分用ppt截图讲应该就可以了，不用live demo讲）

在终端打开修复前后的对比：
```
diff -u demo/vulnerable/unsafe_home.php demo/fixed/unsafe_home.php
diff -u demo/vulnerable/unsafe_edit_backend.php demo/fixed/unsafe_edit_backend.php
```

### 讲解要点
1. **Prepare 阶段**：先把带 `?` 占位符的 SQL 发给数据库。数据库完成解析和编译，代码的结构就固定下来了。
2. **Bind 阶段**：再用 `bind_param` 单独发送数据。数据不会再经过编译，所以里面即使有 SQL 代码，也只会被当成普通数据。
3. **类型字符串**：`"ss"` 表示两个字符串；`"sssssi"` 表示 5 个字符串加 1 个整数（ID）。

### 修复的 4 个文件
| 文件 | 修复了什么 |
|---|---|
| `unsafe_home.php` | 登录查询（Task 2） |
| `unsafe_edit_backend.php` | 修改资料的两条 UPDATE（Task 3） |
| `unsafe_edit_frontend.php` | 用 session 里的 name 查询。name 来自数据库，看起来可信，但存在二阶注入风险，所以也要绑定 |
| `defense/unsafe.php` | **Task 4 作业要求的文件**，修法和 `unsafe_home.php` 相同 |

task4可以不用管，task4是简化版的修复，我们相当于完成了完整版修复。

---