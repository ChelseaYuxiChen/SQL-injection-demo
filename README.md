# SQL Injection Demo

基于 SEED Lab 的 SQL 注入演示。一个容器跑有漏洞的 PHP 网站，另一个跑 MySQL；`demo/` 里有漏洞版和修复版（prepared statement）的代码，可以随时切换。

## 环境要求

- Docker Desktop（已启动）
- Apple Silicon（M 系列）Mac 可以直接用。Intel Mac 或 Windows 要先改一处，见下面的「非 ARM 电脑」。

## 第一次运行

### 1. 配置 hosts

网站地址是 `www.seed-server.com`，要让这个域名指向本机：

```bash
sudo nano /etc/hosts
```

在文件末尾加一行，保存退出：

```
127.0.0.1   www.seed-server.com
```

Windows 的 hosts 文件在 `C:\Windows\System32\drivers\etc\hosts`，要用管理员身份编辑。

### 2. 构建并启动

在仓库根目录运行：

```bash
docker compose up -d --build
```

第一次启动时 MySQL 会自动建库并导入 `image_mysql/sqllab_users.sql`，大约要 20–30 秒，之后数据库才能连上。用 `docker ps` 确认 `www-10.9.0.5` 和 `mysql-10.9.0.6` 两个容器都在运行。

### 3. 打开网站

http://www.seed-server.com:8080/index.html

## 之后再用

```bash
docker compose up -d      # 启动（不用重新 build）
docker compose down       # 停止
```

## 账号和密码

### 网站登录账号

| 用户名 | 密码 |
|---|---|
| Alice | seedalice |
| Boby | seedboby |
| Ryan | seedryan |
| Samy | seedsamy |
| Ted | seedted |
| Admin | seedadmin |

数据库里存的是密码的 SHA1 哈希，不是明文。

### MySQL

| 项目 | 值 |
|---|---|
| root 密码 | `dees` |
| 普通用户 / 密码 | `seed` / `dees`（网站代码用的就是这个账号） |
| 数据库名 | `sqllab_users` |
| 表名 | `credential` |

这些都写在 [image_mysql/Dockerfile](image_mysql/Dockerfile) 里，不需要自己设置，`docker compose up` 时会自动创建。

进入 MySQL 命令行：

```bash
docker exec -it mysql-10.9.0.6 mysql -uroot -pdees sqllab_users
```

进去以后可以这样查看数据：

```sql
SELECT * FROM credential;
```

输入 `exit` 退出。

## 演示脚本

在仓库根目录运行：

```bash
./demo/switch.sh vuln     # 切到漏洞版
./demo/switch.sh fixed    # 切到修复版
./demo/reset_db.sh        # 把数据库恢复成初始状态（攻击改过的工资、密码都会还原）
```

切换版本不需要重启容器，刷新网页就能生效。完整的演示步骤见 [demo/DEMO.md](demo/DEMO.md)。

注意：容器一启动，网站跑的是 `image_www/Code` 里的代码，也就是**修复版**。演示攻击前要先运行 `./demo/switch.sh vuln`。每次重新 build 或重建容器后，都会回到修复版。

## 非 ARM 电脑（Intel Mac / Windows）

把 [image_www/Dockerfile](image_www/Dockerfile) 的第一行改成：

```dockerfile
FROM handsonsecurity/seed-server:apache-php
```

然后重新运行 `docker compose up -d --build`。这处修改不要提交到仓库。

## 常见问题

**网页打不开**：检查 hosts 有没有加，并用 `docker ps` 看容器是否在运行。

**登录时报数据库连接错误**：刚启动时 MySQL 还在初始化，等半分钟再试。

**想把数据库完全重建**：

```bash
docker compose down
rm -rf mysql_data
docker compose up -d
```

`mysql_data/` 是数据库在本地的数据目录，已经写进 `.gitignore`，不会被提交。
