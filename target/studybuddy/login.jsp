<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>登录 - 校园学习搭子匹配系统</title>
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
        }
        .login-container {
            background: white;
            padding: 40px;
            border-radius: 10px;
            box-shadow: 0 15px 35px rgba(0, 0, 0, 0.2);
            width: 400px;
        }
        .login-header {
            text-align: center;
            margin-bottom: 30px;
        }
        .login-header h1 {
            color: #333;
            font-size: 28px;
            margin-bottom: 10px;
        }
        .login-header p {
            color: #666;
            font-size: 14px;
        }
        .form-group {
            margin-bottom: 20px;
        }
        .form-group label {
            display: block;
            color: #333;
            margin-bottom: 8px;
            font-size: 14px;
        }
        .form-group input {
            width: 100%;
            padding: 12px;
            border: 1px solid #ddd;
            border-radius: 5px;
            font-size: 14px;
            transition: border-color 0.3s;
        }
        .form-group input:focus {
            outline: none;
            border-color: #667eea;
        }
        .btn-login {
            width: 100%;
            padding: 12px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 5px;
            font-size: 16px;
            cursor: pointer;
            transition: transform 0.3s;
        }
        .btn-login:hover {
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
        .form-footer a:hover {
            text-decoration: underline;
        }
        .error-msg {
            color: #ff4757;
            font-size: 12px;
            margin-top: 5px;
            display: none;
        }
    </style>
</head>
<body>
    <div class="login-container">
        <div class="login-header">
            <h1>校园学习搭子匹配系统</h1>
            <p>找到志同道合的学习伙伴</p>
        </div>
        <form id="loginForm">
            <div class="form-group">
                <label>学号</label>
                <input type="text" name="username" id="username" required placeholder="请输入学号">
                <div class="error-msg" id="usernameError"></div>
            </div>
            <div class="form-group">
                <label>密码</label>
                <input type="password" name="password" id="password" required placeholder="请输入密码">
                <div class="error-msg" id="passwordError"></div>
            </div>
            <div class="form-group">
                <button type="submit" class="btn-login">登 录</button>
            </div>
            <div class="form-footer">
                <a href="register.jsp">还没有账号？立即注册</a>
            </div>
        </form>
    </div>

    <script src="https://cdn.bootcdn.net/ajax/libs/jquery/3.6.4/jquery.min.js"></script>
    <script>
        $(document).ready(function() {
            $('#loginForm').submit(function(e) {
                e.preventDefault();

                var username = $('#username').val();
                var password = $('#password').val();

                if (!username) {
                    $('#usernameError').text('请输入学号').show();
                    return;
                }
                if (!password) {
                    $('#passwordError').text('请输入密码').show();
                    return;
                }

                $.ajax({
                    url: 'user',
                    type: 'POST',
                    data: {
                        action: 'login',
                        username: username,
                        password: password
                    },
                    success: function(response) {
                        var result = JSON.parse(response);
                        if (result.code === 200) {
                            alert('登录成功！');
                            window.location.href = 'index.jsp';
                        } else {
                            alert(result.message);
                        }
                    },
                    error: function() {
                        alert('请求失败，请稍后重试');
                    }
                });
            });

            $('#username, #password').focus(function() {
                $(this).next('.error-msg').hide();
            });
        });
    </script>
</body>
</html>
