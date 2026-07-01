# 校园学习搭子匹配系统 (StudyBuddy)

基于 Java Servlet + JSP 的校园学习搭子匹配平台，帮助学生找到合适的学习伙伴。

## 功能概览

| 模块 | 说明 |
|------|------|
| 用户注册/登录 | 学号注册，MD5 加密，Session 鉴权 |
| 需求广场 | 发布、浏览、筛选学习需求 |
| 智能匹配 | 六维加权算法推荐 Top10 搭子 |
| 匹配请求 | 发送/接受/拒绝匹配请求 |
| 即时聊天 | 匹配成功后实时对话（轮询） |
| 评价系统 | 1-5 星评价 + 信誉度动态更新 |
| 学习小组 | 创建/加入/退出/解散小组 |

## 技术栈

| 层 | 技术 |
|----|------|
| 前端 | JSP + HTML5 + CSS3 + 原生 JavaScript |
| 后端 | Java 17 + Servlet 4.0 + JDBC |
| 数据库 | MySQL 8.0 |
| 连接池 | HikariCP 5.1 |
| 构建 | Maven 3 |
| 服务器 | Apache Tomcat 9.0 |

## 快速启动

### 1. 初始化数据库

```bash
mysql -u root -p < doc/database.sql
```

### 2. 修改配置

编辑 `src/main/resources/jdbc.properties`，修改数据库密码：

```properties
url=jdbc:mysql://localhost:3306/studybuddy?useSSL=false&serverTimezone=UTC&characterEncoding=utf8
username=root
password=你的密码
```

### 3. 编译打包

```bash
mvn clean package -DskipTests
```

### 4. 部署运行

```bash
# 复制 WAR 到 Tomcat
cp target/studybuddy.war /path/to/tomcat/webapps/

# 启动 Tomcat
/path/to/tomcat/bin/startup.bat   # Windows
/path/to/tomcat/bin/startup.sh    # Linux/Mac
```

### 5. 访问

浏览器打开 `http://localhost:8080/studybuddy/`

## 项目结构

```
├── src/main/java/com/campus/studybuddy/
│   ├── controller/          # Servlet 控制器（反射分发）
│   │   ├── BaseServlet      # 基类，action 参数 → 方法反射
│   │   ├── UserServlet      # 用户注册/登录/更新
│   │   ├── DemandServlet    # 需求 CRUD
│   │   ├── MatchServlet     # 匹配推荐 + 请求管理
│   │   ├── ChatServlet      # 聊天消息
│   │   ├── RatingServlet    # 评价提交/查询
│   │   └── StudyGroupServlet# 学习小组
│   ├── dao/                 # 数据访问层（JDBC + HikariCP）
│   ├── model/               # 实体类
│   ├── service/             # 业务逻辑（UserService, MatchingService）
│   └── util/                # 工具类（MD5Util）
├── src/main/resources/
│   └── jdbc.properties      # 数据库配置
├── WebContent/              # Web 根目录
│   ├── *.jsp                # 9 个页面
│   └── WEB-INF/web.xml
├── doc/
│   ├── database.sql         # 建库脚本（含测试数据）
│   ├── 运行指南.md           # 环境要求 + 部署步骤 + API 说明
│   ├── 运行部署指南.md       # 完整操作流程速查
│   └── uml/                 # PlantUML 源文件（23 个）
└── pom.xml                  # Maven 配置
```

## 系统架构

```
浏览器 ──HTTP──→ Tomcat ──→ JSP (视图)
                        └──→ Servlet (控制)
                              ├──→ Service (业务)
                              └──→ DAO (数据) ──JDBC──→ MySQL
```

## 测试账号

数据库初始化后自带测试数据：

| 学号 | 密码 | 姓名 |
|------|------|------|
| 2021001001 | 123456 | jxh |
| 2021001002 | 123456 | jxh |
| 2021001003 | 123456 | jxh |

## 文档

- [运行指南](doc/运行指南.md) — 环境要求、部署步骤、API 接口文档
- [运行部署指南](doc/运行部署指南.md) — 完整操作流程速查
- [UML 图](doc/uml/) — 用例图、活动图、顺序图、类图、架构图等 PlantUML 源文件
