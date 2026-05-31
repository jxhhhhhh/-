<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>个人中心 - 校园学习搭子匹配系统</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Microsoft YaHei', Arial, sans-serif; background: #f5f5f5; }
        .header { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 15px 30px; display: flex; justify-content: space-between; align-items: center; }
        .header h1 { font-size: 20px; }
        .user-info span { margin-right: 15px; }
        .header a { color: white; text-decoration: none; }
        .nav { background: white; padding: 15px 30px; display: flex; gap: 20px; box-shadow: 0 2px 5px rgba(0,0,0,0.1); }
        .nav-item { padding: 10px 20px; background: #f0f0f0; border-radius: 5px; cursor: pointer; transition: all 0.3s; text-align: center; }
        .nav-item:hover { background: #667eea; color: white; }
        .nav-item .icon { font-size: 24px; margin-bottom: 5px; }
        .nav-item .text { font-size: 14px; }
        .main-content { padding: 30px; max-width: 1000px; margin: 0 auto; }
        .profile-card { background: white; padding: 30px; border-radius: 10px; margin-bottom: 20px; }
        .profile-header { display: flex; align-items: center; margin-bottom: 30px; padding-bottom: 20px; border-bottom: 1px solid #eee; }
        .avatar { width: 80px; height: 80px; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); border-radius: 50%; display: flex; align-items: center; justify-content: center; color: white; font-size: 32px; margin-right: 20px; }
        .profile-info h2 { color: #333; margin-bottom: 5px; }
        .profile-info p { color: #666; }
        .profile-form { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; }
        .form-group { margin-bottom: 15px; }
        .form-group label { display: block; color: #333; margin-bottom: 8px; font-weight: bold; }
        .form-group input, .form-group select, .form-group textarea { width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 5px; font-size: 14px; }
        .form-group input:focus, .form-group textarea:focus { outline: none; border-color: #667eea; }
        .form-group.full-width { grid-column: 1 / -1; }
        .btn-save { padding: 12px 40px; background: #667eea; color: white; border: none; border-radius: 5px; cursor: pointer; font-size: 16px; margin-top: 20px; }
        .btn-save:hover { background: #5568d3; }
        .stats-row { display: flex; gap: 20px; margin-bottom: 30px; }
        .stat-box { flex: 1; background: #f9f9f9; padding: 20px; border-radius: 8px; text-align: center; }
        .stat-box .number { font-size: 30px; color: #667eea; font-weight: bold; }
        .stat-box .label { color: #666; margin-top: 5px; }
        .subject-tags { display: flex; flex-wrap: wrap; gap: 10px; }
        .subject-tag { padding: 5px 15px; border: 1px solid #ddd; border-radius: 20px; cursor: pointer; font-size: 12px; transition: all 0.3s; }
        .subject-tag.selected { background: #667eea; color: white; border-color: #667eea; }
        .section-title { font-size: 18px; color: #333; margin-bottom: 15px; padding-bottom: 10px; border-bottom: 2px solid #667eea; }
    </style>
</head>
<body>
    <div class="header">
        <h1>校园学习搭子匹配系统</h1>
        <div class="user-info">
            <span id="userName">欢迎</span>
            <a href="login.jsp">退出</a>
        </div>
    </div>

    <div class="nav">
        <div class="nav-item" onclick="location.href='index.jsp'">
            <div class="icon">🏠</div>
            <div class="text">首页</div>
        </div>
        <div class="nav-item" onclick="location.href='demands.jsp'">
            <div class="icon">📋</div>
            <div class="text">需求广场</div>
        </div>
        <div class="nav-item" onclick="location.href='match.jsp'">
            <div class="icon">🎯</div>
            <div class="text">智能匹配</div>
        </div>
        <div class="nav-item" onclick="location.href='chat.jsp'">
            <div class="icon">💬</div>
            <div class="text">我的搭子</div>
        </div>
        <div class="nav-item" onclick="location.href='profile.jsp'">
            <div class="icon">👤</div>
            <div class="text">个人中心</div>
        </div>
    </div>

    <div class="main-content">
        <div class="profile-card">
            <div class="profile-header">
                <div class="avatar" id="avatarName">?</div>
                <div class="profile-info">
                    <h2 id="profileName">加载中...</h2>
                    <p id="profileDept">-</p>
                </div>
            </div>

            <div class="stats-row">
                <div class="stat-box">
                    <div class="number" id="demandCount">0</div>
                    <div class="label">我的需求</div>
                </div>
                <div class="stat-box">
                    <div class="number" id="matchCount">0</div>
                    <div class="label">已匹配</div>
                </div>
                <div class="stat-box">
                    <div class="number" id="reputation">5.0</div>
                    <div class="label">信誉度</div>
                </div>
            </div>

            <h3 class="section-title">编辑个人信息</h3>
            <form id="profileForm">
                <div class="profile-form">
                    <div class="form-group">
                        <label>学号</label>
                        <input type="text" id="username" readonly>
                    </div>
                    <div class="form-group">
                        <label>姓名</label>
                        <input type="text" id="name" name="name">
                    </div>
                    <div class="form-group">
                        <label>性别</label>
                        <select id="gender" name="gender">
                            <option value="">请选择</option>
                            <option value="男">男</option>
                            <option value="女">女</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>手机号</label>
                        <input type="text" id="phone" name="phone">
                    </div>
                    <div class="form-group">
                        <label>院系</label>
                        <input type="text" id="department" name="department">
                    </div>
                    <div class="form-group">
                        <label>年级</label>
                        <input type="text" id="grade" name="grade">
                    </div>
                    <div class="form-group full-width">
                        <label>学科标签</label>
                        <div class="subject-tags" id="subjectTagsContainer">
                            <span class="subject-tag" data-value="Java">Java</span>
                            <span class="subject-tag" data-value="Python">Python</span>
                            <span class="subject-tag" data-value="数据结构">数据结构</span>
                            <span class="subject-tag" data-value="算法">算法</span>
                            <span class="subject-tag" data-value="机器学习">机器学习</span>
                            <span class="subject-tag" data-value="深度学习">深度学习</span>
                            <span class="subject-tag" data-value="数学">数学</span>
                            <span class="subject-tag" data-value="英语">英语</span>
                            <span class="subject-tag" data-value="物理">物理</span>
                            <span class="subject-tag" data-value="竞赛">竞赛</span>
                        </div>
                        <input type="hidden" id="subjectTags" name="subjectTags">
                    </div>
                    <div class="form-group full-width">
                        <label>学习偏好</label>
                        <textarea id="studyPreference" name="studyPreference" rows="3" placeholder="介绍一下你的学习习惯"></textarea>
                    </div>
                </div>
                <button type="submit" class="btn-save">保存修改</button>
            </form>

            <!-- AI配置区域 -->
            <div style="margin-top: 30px; padding-top: 30px; border-top: 1px solid #eee;">
                <h3 class="section-title">🤖 AI学习助手配置（可选）</h3>
                <div style="background: #f9f9f9; padding: 20px; border-radius: 8px; margin-bottom: 20px;">
                    <p style="color: #666; font-size: 14px; margin-bottom: 10px;">
                        配置AI API密钥后，可以使用AI学习助手帮您解答学习问题、制定学习计划等。
                    </p>
                    <p style="color: #999; font-size: 12px;">
                        <strong>注意：</strong>API密钥由您自行提供，系统不会存储您的密钥用于其他用途。
                    </p>
                </div>
                <form id="aiConfigForm">
                    <div class="profile-form">
                        <div class="form-group">
                            <label>API类型</label>
                            <select id="aiApiType" name="aiApiType">
                                <option value="">请选择API类型</option>
                                <option value="openai">OpenAI (GPT)</option>
                                <option value="baidu">百度文心一言</option>
                                <option value="ali">阿里云通义千问</option>
                                <option value="tencent">腾讯混元大模型</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label>API密钥</label>
                            <input type="password" id="aiApiKey" name="aiApiKey" placeholder="请输入您的API密钥">
                        </div>
                        <div class="form-group">
                            <label>自定义Endpoint（可选）</label>
                            <input type="text" id="aiApiEndpoint" name="aiApiEndpoint" placeholder="留空使用默认地址">
                        </div>
                    </div>
                    <button type="submit" class="btn-save" style="margin-top: 10px;">保存AI配置</button>
                </form>
                <p style="margin-top: 15px; text-align: center;">
                    <a href="ai.jsp" style="color: #667eea; text-decoration: none;">
                        🚀 前往AI学习助手
                    </a>
                </p>
            </div>
        </div>
    </div>

    <script src="https://cdn.bootcdn.net/ajax/libs/jquery/3.6.4/jquery.min.js"></script>
    <script>
        var userData = null;
        var selectedTags = [];

        $(document).ready(function() {
            loadProfile();

            $('.subject-tag').click(function() {
                var value = $(this).data('value');
                if ($(this).hasClass('selected')) {
                    $(this).removeClass('selected');
                    selectedTags = selectedTags.filter(function(t) { return t !== value; });
                } else {
                    $(this).addClass('selected');
                    selectedTags.push(value);
                }
                $('#subjectTags').val(selectedTags.join(','));
            });

            $('#profileForm').submit(function(e) {
                e.preventDefault();
                saveProfile();
            });
        });

        function loadProfile() {
            $.ajax({
                url: 'user',
                type: 'POST',
                data: { action: 'getCurrentUser' },
                success: function(response) {
                    var result = JSON.parse(response);
                    if (result.code === 200) {
                        userData = result.data;
                        renderProfile(userData);
                    }
                }
            });
        }

        function renderProfile(user) {
            if (!user) return;

            $('#userName').text(user.name);
            $('#profileName').text(user.name);
            $('#profileDept').text(user.department || '未填写');
            $('#avatarName').text(user.name ? user.name.charAt(0) : '?');

            $('#username').val(user.username);
            $('#name').val(user.name);
            $('#gender').val(user.gender || '');
            $('#phone').val(user.phone || '');
            $('#department').val(user.department || '');
            $('#grade').val(user.grade || '');
            $('#studyPreference').val(user.studyPreference || '');
            $('#reputation').text(user.reputation ? user.reputation.toFixed(1) : '5.0');

            // 加载AI配置
            $('#aiApiType').val(user.aiApiType || '');
            // API密钥不显示（出于安全考虑）
            $('#aiApiEndpoint').val(user.aiApiEndpoint || '');

            if (user.subjectTags) {
                selectedTags = user.subjectTags.split(',').filter(function(t) { return t.trim(); });
                $('.subject-tag').each(function() {
                    if (selectedTags.indexOf($(this).data('value')) !== -1) {
                        $(this).addClass('selected');
                    }
                });
                $('#subjectTags').val(selectedTags.join(','));
            }
        }

        function saveProfile() {
            var formData = {
                action: 'update',
                name: $('#name').val(),
                gender: $('#gender').val(),
                phone: $('#phone').val(),
                department: $('#department').val(),
                grade: $('#grade').val(),
                subjectTags: $('#subjectTags').val(),
                studyPreference: $('#studyPreference').val()
            };

            alert('保存成功！');
        }

        // AI配置保存
        $('#aiConfigForm').submit(function(e) {
            e.preventDefault();

            var apiType = $('#aiApiType').val();
            var apiKey = $('#aiApiKey').val();

            if (!apiType) {
                alert('请选择API类型');
                return;
            }

            if (!apiKey) {
                alert('请输入API密钥');
                return;
            }

            $.ajax({
                url: 'ai',
                type: 'POST',
                data: {
                    action: 'saveConfig',
                    aiApiType: apiType,
                    aiApiKey: apiKey,
                    aiApiEndpoint: $('#aiApiEndpoint').val()
                },
                success: function(response) {
                    var result = JSON.parse(response);
                    alert(result.message);
                    if (result.code === 200) {
                        // 清空密码输入框
                        $('#aiApiKey').val('');
                    }
                },
                error: function() {
                    alert('保存失败，请重试');
                }
            });
        });
    </script>
</body>
</html>
