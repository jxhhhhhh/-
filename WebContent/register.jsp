<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>注册 - 校园学习搭子匹配系统</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        body {
            font-family: 'Microsoft YaHei', Arial, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 20px;
        }
        .register-container {
            background: white;
            padding: 40px;
            border-radius: 10px;
            box-shadow: 0 15px 35px rgba(0, 0, 0, 0.2);
            width: 500px;
            max-height: 90vh;
            overflow-y: auto;
        }
        .register-header {
            text-align: center;
            margin-bottom: 30px;
        }
        .register-header h1 {
            color: #333;
            font-size: 24px;
            margin-bottom: 10px;
        }
        .form-group {
            margin-bottom: 15px;
        }
        .form-group label {
            display: block;
            color: #333;
            margin-bottom: 5px;
            font-size: 14px;
        }
        .form-group input, .form-group select, .form-group textarea {
            width: 100%;
            padding: 10px;
            border: 1px solid #ddd;
            border-radius: 5px;
            font-size: 14px;
        }
        .form-group input:focus, .form-group select:focus, .form-group textarea:focus {
            outline: none;
            border-color: #667eea;
        }
        .form-row {
            display: flex;
            gap: 15px;
        }
        .form-row .form-group {
            flex: 1;
        }
        .subject-tags {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
        }
        .subject-tag {
            padding: 5px 15px;
            border: 1px solid #ddd;
            border-radius: 20px;
            cursor: pointer;
            font-size: 12px;
            transition: all 0.3s;
        }
        .subject-tag.selected {
            background: #667eea;
            color: white;
            border-color: #667eea;
        }
        .btn-register {
            width: 100%;
            padding: 12px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 5px;
            font-size: 16px;
            cursor: pointer;
            margin-top: 10px;
        }
        .btn-register:hover {
            transform: translateY(-2px);
        }
        .form-footer {
            text-align: center;
            margin-top: 20px;
        }
        .form-footer a {
            color: #667eea;
            text-decoration: none;
            font-size: 14px;
        }
    </style>
</head>
<body>
    <div class="register-container">
        <div class="register-header">
            <h1>校园学习搭子匹配系统</h1>
            <p>创建账号，开始寻找学习搭子</p>
        </div>
        <form id="registerForm">
            <div class="form-row">
                <div class="form-group">
                    <label>学号 *</label>
                    <input type="text" name="username" id="username" required placeholder="请输入学号">
                </div>
                <div class="form-group">
                    <label>姓名 *</label>
                    <input type="text" name="name" id="name" required placeholder="请输入姓名">
                </div>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label>密码 *</label>
                    <input type="password" name="password" id="password" required placeholder="请输入密码">
                </div>
                <div class="form-group">
                    <label>确认密码 *</label>
                    <input type="password" name="confirmPassword" id="confirmPassword" required placeholder="请确认密码">
                </div>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label>性别</label>
                    <select name="gender" id="gender">
                        <option value="">请选择</option>
                        <option value="男">男</option>
                        <option value="女">女</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>手机号</label>
                    <input type="text" name="phone" id="phone" placeholder="请输入手机号">
                </div>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label>院系</label>
                    <input type="text" name="department" id="department" placeholder="请输入院系">
                </div>
                <div class="form-group">
                    <label>年级</label>
                    <input type="text" name="grade" id="grade" placeholder="如：2021级">
                </div>
            </div>
            <div class="form-group">
                <label>学科标签（可多选）</label>
                <div class="subject-tags">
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
                <input type="hidden" name="subjectTags" id="subjectTags">
            </div>
            <div class="form-group">
                <label>学习偏好</label>
                <textarea name="studyPreference" id="studyPreference" rows="3" placeholder="介绍一下你的学习习惯和偏好"></textarea>
            </div>
            <div class="form-group">
                <button type="submit" class="btn-register">注 册</button>
            </div>
            <div class="form-footer">
                <a href="login.jsp">已有账号？立即登录</a>
            </div>
        </form>
    </div>

    <script src="https://cdn.bootcdn.net/ajax/libs/jquery/3.6.4/jquery.min.js"></script>
    <script>
        $(document).ready(function() {
            var selectedTags = [];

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

            $('#registerForm').submit(function(e) {
                e.preventDefault();

                if ($('#password').val() !== $('#confirmPassword').val()) {
                    alert('两次密码输入不一致');
                    return;
                }

                var formData = {
                    action: 'register',
                    username: $('#username').val(),
                    password: $('#password').val(),
                    name: $('#name').val(),
                    gender: $('#gender').val(),
                    phone: $('#phone').val(),
                    department: $('#department').val(),
                    grade: $('#grade').val(),
                    subjectTags: $('#subjectTags').val(),
                    studyPreference: $('#studyPreference').val()
                };

                $.ajax({
                    url: 'user',
                    type: 'POST',
                    data: formData,
                    success: function(response) {
                        var result = JSON.parse(response);
                        if (result.code === 200) {
                            alert('注册成功！请登录');
                            window.location.href = 'login.jsp';
                        } else {
                            alert(result.message);
                        }
                    },
                    error: function() {
                        alert('请求失败，请稍后重试');
                    }
                });
            });
        });
    </script>
</body>
</html>
