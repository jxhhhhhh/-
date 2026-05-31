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
    <title>AI学习助手 - 校园学习搭子匹配系统</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Microsoft YaHei', Arial, sans-serif; background: #f5f5f5; height: 100vh; }
        .header { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 15px 30px; display: flex; justify-content: space-between; align-items: center; }
        .header h1 { font-size: 20px; }
        .user-info span { margin-right: 15px; }
        .header a { color: white; text-decoration: none; }
        .main-container { display: flex; height: calc(100vh - 60px); }
        .sidebar { width: 280px; background: white; border-right: 1px solid #eee; padding: 20px; }
        .sidebar-title { font-weight: bold; color: #333; margin-bottom: 20px; padding-bottom: 10px; border-bottom: 2px solid #667eea; }
        .quick-questions { margin-top: 20px; }
        .quick-questions p { color: #666; font-size: 14px; margin-bottom: 10px; }
        .quick-btn { display: block; width: 100%; padding: 10px; margin-bottom: 10px; background: #f5f5f5; border: none; border-radius: 5px; cursor: pointer; text-align: left; transition: all 0.3s; }
        .quick-btn:hover { background: #667eea; color: white; }
        .chat-area { flex: 1; display: flex; flex-direction: column; background: #f9f9f9; }
        .chat-header { padding: 20px; background: white; border-bottom: 1px solid #eee; font-weight: bold; color: #333; }
        .chat-messages { flex: 1; overflow-y: auto; padding: 20px; }
        .message { margin-bottom: 15px; display: flex; }
        .message.sent { justify-content: flex-end; }
        .message.received { justify-content: flex-start; }
        .message .avatar { width: 40px; height: 40px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 16px; margin-right: 10px; }
        .message.sent .avatar { background: #667eea; color: white; }
        .message.received .avatar { background: #4CAF50; color: white; }
        .message .bubble { max-width: 70%; padding: 12px 16px; border-radius: 15px; }
        .message.sent .bubble { background: #667eea; color: white; border-bottom-right-radius: 0; }
        .message.received .bubble { background: white; color: #333; border-bottom-left-radius: 0; box-shadow: 0 2px 5px rgba(0,0,0,0.1); }
        .message .time { font-size: 11px; color: #999; margin-top: 5px; }
        .chat-input { padding: 20px; background: white; border-top: 1px solid #eee; display: flex; gap: 10px; }
        .chat-input textarea { flex: 1; padding: 12px; border: 1px solid #ddd; border-radius: 10px; resize: none; font-size: 14px; }
        .chat-input button { padding: 12px 30px; background: #667eea; color: white; border: none; border-radius: 10px; cursor: pointer; }
        .chat-input button:hover { background: #5568d3; }
        .no-config { flex: 1; display: flex; flex-direction: column; align-items: center; justify-content: center; color: #666; }
        .no-config .icon { font-size: 64px; margin-bottom: 20px; }
        .no-config a { color: #667eea; text-decoration: none; }
        .loading { color: #667eea; text-align: center; padding: 20px; }
        .typing-indicator { display: flex; align-items: center; color: #667eea; }
        .typing-indicator span { width: 8px; height: 8px; border-radius: 50%; background: #667eea; margin: 0 2px; animation: typing 1.4s infinite ease-in-out; }
        .typing-indicator span:nth-child(1) { animation-delay: 0s; }
        .typing-indicator span:nth-child(2) { animation-delay: 0.2s; }
        .typing-indicator span:nth-child(3) { animation-delay: 0.4s; }
        @keyframes typing { 0%, 80%, 100% { transform: scale(0.6); opacity: 0.5; } 40% { transform: scale(1); opacity: 1; } }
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

    <div class="main-container">
        <div class="sidebar">
            <div class="sidebar-title">🤖 AI学习助手</div>
            <div style="color: #666; font-size: 12px; line-height: 1.5;">
                配置您的AI API密钥后，可以使用AI助手帮您：<br>
                • 学习问题解答<br>
                • 学习计划制定<br>
                • 搭子匹配建议
            </div>
            
            <div class="quick-questions">
                <p>快速提问：</p>
                <button class="quick-btn" onclick="sendQuickQuestion('帮我制定一份Java学习计划')">📚 Java学习计划</button>
                <button class="quick-btn" onclick="sendQuickQuestion('如何提高编程能力？')">💻 编程能力提升</button>
                <button class="quick-btn" onclick="sendQuickQuestion('考研复习建议')">📖 考研复习建议</button>
                <button class="quick-btn" onclick="sendQuickQuestion('如何高效学习？')">⏰ 高效学习方法</button>
            </div>
        </div>

        <div class="chat-area">
            <div class="chat-header">
                <span style="font-size: 20px; margin-right: 10px;">🤖</span> AI学习助手
            </div>

            <div id="chatContent" class="chat-messages">
                <div class="loading">加载中...</div>
            </div>

            <div id="chatInputArea" class="chat-input" style="display: none;">
                <textarea id="messageInput" placeholder="输入您的问题..." rows="3" onkeypress="handleKeyPress(event)"></textarea>
                <button onclick="sendMessage()">发送</button>
            </div>
        </div>
    </div>

    <script src="https://cdn.bootcdn.net/ajax/libs/jquery/3.6.4/jquery.min.js"></script>
    <script>
        $(document).ready(function() {
            checkAIConfig();

            $.ajax({
                url: 'user',
                type: 'POST',
                data: { action: 'getCurrentUser' },
                success: function(response) {
                    var result = JSON.parse(response);
                    if (result.code === 200) {
                        $('#userName').text(result.data.name);
                    }
                }
            });
        });

        function checkAIConfig() {
            $.ajax({
                url: 'ai',
                type: 'POST',
                data: { action: 'getConfig' },
                success: function(response) {
                    var result = JSON.parse(response);
                    if (result.code === 200) {
                        if (result.data.hasConfigured) {
                            $('#chatInputArea').show();
                            $('#chatContent').html('<div class="message received"><div class="avatar">🤖</div><div class="bubble">您好！我是您的AI学习助手，有什么可以帮您的？</div></div>');
                        } else {
                            $('#chatContent').html('<div class="no-config"><div class="icon">🔑</div><h3>未配置AI API</h3><p>请先在 <a href="profile.jsp">个人中心</a> 配置您的AI API密钥</p></div>');
                            $('#chatInputArea').hide();
                        }
                    }
                }
            });
        }

        function sendMessage() {
            var content = $('#messageInput').val().trim();
            if (!content) return;

            // 添加用户消息
            $('#chatContent').append('<div class="message sent"><div class="avatar">👤</div><div class="bubble">' + content + '</div></div>');
            $('#messageInput').val('');
            $('#chatContent').scrollTop($('#chatContent')[0].scrollHeight);

            // 显示正在输入
            $('#chatContent').append('<div class="message received" id="typing"><div class="avatar">🤖</div><div class="bubble"><div class="typing-indicator"><span></span><span></span><span></span></div></div></div>');
            $('#chatContent').scrollTop($('#chatContent')[0].scrollHeight);

            $.ajax({
                url: 'ai',
                type: 'POST',
                data: { action: 'chat', message: content },
                success: function(response) {
                    var result = JSON.parse(response);
                    $('#typing').remove();
                    
                    if (result.code === 200) {
                        $('#chatContent').append('<div class="message received"><div class="avatar">🤖</div><div class="bubble">' + result.data.response + '</div></div>');
                    } else {
                        $('#chatContent').append('<div class="message received"><div class="avatar">🤖</div><div class="bubble" style="background: #fff3e0; color: #e65100;">❌ ' + result.message + '</div></div>');
                    }
                    $('#chatContent').scrollTop($('#chatContent')[0].scrollHeight);
                },
                error: function() {
                    $('#typing').remove();
                    $('#chatContent').append('<div class="message received"><div class="avatar">🤖</div><div class="bubble" style="background: #ffebee; color: #c62828;">❌ 请求失败，请稍后重试</div></div>');
                    $('#chatContent').scrollTop($('#chatContent')[0].scrollHeight);
                }
            });
        }

        function sendQuickQuestion(question) {
            $('#messageInput').val(question);
            sendMessage();
        }

        function handleKeyPress(event) {
            if (event.key === 'Enter' && !event.shiftKey) {
                event.preventDefault();
                sendMessage();
            }
        }
    </script>
</body>
</html>
