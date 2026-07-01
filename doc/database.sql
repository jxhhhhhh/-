-- 校园学习搭子匹配系统 数据库脚本
-- 创建数据库
CREATE DATABASE IF NOT EXISTS studybuddy DEFAULT CHARSET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE studybuddy;

-- 用户表
CREATE TABLE IF NOT EXISTS user (
    user_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '用户ID',
    username VARCHAR(20) UNIQUE NOT NULL COMMENT '用户名(学号)',
    password VARCHAR(64) NOT NULL COMMENT '密码(MD5加密)',
    name VARCHAR(50) NOT NULL COMMENT '姓名',
    gender VARCHAR(10) COMMENT '性别',
    department VARCHAR(100) COMMENT '院系',
    grade VARCHAR(20) COMMENT '年级',
    phone VARCHAR(11) COMMENT '手机号',
    subject_tags VARCHAR(500) COMMENT '学科标签(逗号分隔)',
    study_preference TEXT COMMENT '学习偏好',
    reputation DOUBLE DEFAULT 5.0 COMMENT '信誉度',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间',
    is_admin BOOLEAN DEFAULT FALSE COMMENT '是否管理员',
    INDEX idx_username (username),
    INDEX idx_department (department)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- 学习需求表
CREATE TABLE IF NOT EXISTS study_demand (
    demand_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '需求ID',
    user_id INT NOT NULL COMMENT '发布者ID',
    category VARCHAR(50) NOT NULL COMMENT '分类(学习/运动/竞赛/考研/留学/兴趣/求职/其他)',
    subject_tag VARCHAR(50) NOT NULL COMMENT '学科标签',
    goal TEXT NOT NULL COMMENT '学习目标',
    schedule VARCHAR(200) COMMENT '学习时间安排',
    location_pref VARCHAR(200) COMMENT '位置偏好',
    study_method VARCHAR(50) COMMENT '学习方式',
    status VARCHAR(20) DEFAULT 'pending' COMMENT '状态(pending/matched/expired)',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    expire_time DATETIME COMMENT '过期时间',
    FOREIGN KEY (user_id) REFERENCES user(user_id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_category (category),
    INDEX idx_subject_tag (subject_tag),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学习需求表';

-- 匹配请求表
CREATE TABLE IF NOT EXISTS match_request (
    request_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '请求ID',
    sender_id INT NOT NULL COMMENT '发送者ID',
    receiver_id INT NOT NULL COMMENT '接收者ID',
    demand_id INT NOT NULL COMMENT '关联需求ID',
    message TEXT COMMENT '附言',
    status VARCHAR(20) DEFAULT 'pending' COMMENT '状态(pending/accepted/rejected/expired)',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    FOREIGN KEY (sender_id) REFERENCES user(user_id) ON DELETE CASCADE,
    FOREIGN KEY (receiver_id) REFERENCES user(user_id) ON DELETE CASCADE,
    FOREIGN KEY (demand_id) REFERENCES study_demand(demand_id) ON DELETE CASCADE,
    INDEX idx_sender_id (sender_id),
    INDEX idx_receiver_id (receiver_id),
    INDEX idx_status (status),
    INDEX idx_request_pair (sender_id, receiver_id, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='匹配请求表';

-- 匹配记录表
CREATE TABLE IF NOT EXISTS match_record (
    match_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '匹配ID',
    user_a_id INT NOT NULL COMMENT '用户A ID',
    user_b_id INT NOT NULL COMMENT '用户B ID',
    demand_id INT COMMENT '关联需求ID',
    match_score DECIMAL(5,2) DEFAULT 0 COMMENT '匹配分数',
    match_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '匹配时间',
    end_time DATETIME COMMENT '结束时间',
    status VARCHAR(20) DEFAULT 'active' COMMENT '状态(active/completed/cancelled)',
    FOREIGN KEY (user_a_id) REFERENCES user(user_id) ON DELETE CASCADE,
    FOREIGN KEY (user_b_id) REFERENCES user(user_id) ON DELETE CASCADE,
    FOREIGN KEY (demand_id) REFERENCES study_demand(demand_id) ON DELETE SET NULL,
    INDEX idx_user_a_id (user_a_id),
    INDEX idx_user_b_id (user_b_id),
    INDEX idx_status (status),
    INDEX idx_match_pair (user_a_id, user_b_id, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='匹配记录表';

-- 聊天消息表
CREATE TABLE IF NOT EXISTS chat_message (
    message_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '消息ID',
    sender_id INT NOT NULL COMMENT '发送者ID',
    receiver_id INT NOT NULL COMMENT '接收者ID',
    content TEXT NOT NULL COMMENT '消息内容',
    message_type VARCHAR(20) DEFAULT 'text' COMMENT '消息类型(text/system)',
    send_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '发送时间',
    is_read BOOLEAN DEFAULT FALSE COMMENT '已读标记',
    FOREIGN KEY (sender_id) REFERENCES user(user_id) ON DELETE CASCADE,
    FOREIGN KEY (receiver_id) REFERENCES user(user_id) ON DELETE CASCADE,
    INDEX idx_sender_id (sender_id),
    INDEX idx_receiver_id (receiver_id),
    INDEX idx_send_time (send_time),
    INDEX idx_chat_pair (sender_id, receiver_id, send_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='聊天消息表';

-- 评价表
CREATE TABLE IF NOT EXISTS rating (
    rating_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '评价ID',
    rater_id INT NOT NULL COMMENT '评价者ID',
    rated_id INT NOT NULL COMMENT '被评价者ID',
    match_id INT COMMENT '匹配ID',
    score INT NOT NULL COMMENT '评分(1-5)',
    content TEXT COMMENT '评价内容',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    FOREIGN KEY (rater_id) REFERENCES user(user_id) ON DELETE CASCADE,
    FOREIGN KEY (rated_id) REFERENCES user(user_id) ON DELETE CASCADE,
    FOREIGN KEY (match_id) REFERENCES match_record(match_id) ON DELETE SET NULL,
    INDEX idx_rater_id (rater_id),
    INDEX idx_rated_id (rated_id),
    INDEX idx_match_id (match_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='评价表';

-- 学习小组表
CREATE TABLE IF NOT EXISTS study_group (
    group_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '小组ID',
    name VARCHAR(100) NOT NULL COMMENT '小组名称',
    creator_id INT NOT NULL COMMENT '创建者ID',
    description TEXT COMMENT '小组简介',
    max_members INT DEFAULT 10 COMMENT '最大成员数',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    FOREIGN KEY (creator_id) REFERENCES user(user_id) ON DELETE CASCADE,
    INDEX idx_creator_id (creator_id),
    INDEX idx_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学习小组表';

-- 小组成员表
CREATE TABLE IF NOT EXISTS group_member (
    member_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '成员ID',
    group_id INT NOT NULL COMMENT '小组ID',
    user_id INT NOT NULL COMMENT '用户ID',
    role VARCHAR(20) DEFAULT 'member' COMMENT '角色(creator/member)',
    join_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '加入时间',
    FOREIGN KEY (group_id) REFERENCES study_group(group_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES user(user_id) ON DELETE CASCADE,
    UNIQUE KEY uk_group_user (group_id, user_id),
    INDEX idx_group_id (group_id),
    INDEX idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='小组成员表';

-- ==================== 测试数据 ====================

-- 插入测试用户（6个）
INSERT INTO user (username, password, name, gender, department, grade, phone, subject_tags, study_preference) VALUES
('2021001001', 'e10adc3949ba59abbe56e057f20f883e', 'jxh', '男', '计算机学院', '2021级', '13800138001', 'Java,数据结构,算法', '喜欢在图书馆学习，互相讲解题目'),
('2021001002', 'e10adc3949ba59abbe56e057f20f883e', 'jxh', '女', '计算机学院', '2021级', '13800138002', 'Java,Python,机器学习', '喜欢在实验室学习，讨论技术问题'),
('2021001003', 'e10adc3949ba59abbe56e057f20f883e', 'jxh', '男', '数学学院', '2022级', '13800138003', '数学,物理,竞赛', '喜欢在自习室学习，互相出题训练'),
('2021001004', 'e10adc3949ba59abbe56e057f20f883e', 'jxh', '女', '外语学院', '2021级', '13800138004', '英语,四六级,考研', '喜欢线上学习，互相督促打卡'),
('2021001005', 'e10adc3949ba59abbe56e057f20f883e', 'jxh', '男', '计算机学院', '2022级', '13800138005', '算法,数据结构,秋招', '喜欢刷题，互相讲解算法思路'),
('2021001006', 'e10adc3949ba59abbe56e057f20f883e', 'jxh', '女', '理学院', '2021级', '13800138006', '数学,高数,线性代数', '喜欢在图书馆自习，互相答疑');

-- 插入测试需求（6个）
INSERT INTO study_demand (user_id, category, subject_tag, goal, schedule, location_pref, study_method, status) VALUES
(1, '求职', 'Java', '寻找一起学习Java的伙伴，准备秋招，每天刷算法题互相讲解', '周一至周五晚上7-9点', '图书馆', '互相讲解', 'pending'),
(2, '学习', '机器学习', '寻找机器学习方向的研友，一起复盘论文、讨论模型调优', '周末全天', '实验室', '小组讨论', 'pending'),
(3, '竞赛', '数学', '寻找一起参加数学竞赛的伙伴，互相出题训练', '周六周日上午9-12点', '教学楼', '互相讲解', 'pending'),
(4, '考研', '英语', '寻找考研英语搭子，每天背单词打卡，互相监督', '每天晚上8-10点', '线上', '互相督促', 'pending'),
(5, '求职', '算法', '寻找一起刷LeetCode的伙伴，每天3题，互相讲解思路', '周一至周五晚上7-9点', '自习室', '刷题', 'pending'),
(6, '学习', '数学', '寻找高数/线代学习搭子，互相答疑解惑', '周末下午2-5点', '图书馆', '互相讲解', 'pending');

-- 插入模拟匹配记录（1对已匹配的搭子）
INSERT INTO match_record (user_a_id, user_b_id, demand_id, match_score, status) VALUES
(1, 2, 1, 78.50, 'active');

-- 插入模拟聊天消息
INSERT INTO chat_message (sender_id, receiver_id, content, message_type) VALUES
(1, 2, '你好，我是jxh，看到你的学习需求，我们可以一起学习！', 'text'),
(2, 1, '太好了！我也在找Java方向的搭子，一起加油！', 'text'),
(1, 2, '周末有空去图书馆讨论一下项目吗？', 'text'),
(2, 1, '好的，周六下午怎么样？', 'text');
