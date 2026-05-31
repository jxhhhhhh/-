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
    <title>智能匹配 - 校园学习搭子匹配系统</title>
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
        .main-content { padding: 30px; max-width: 1200px; margin: 0 auto; }
        .page-title { background: white; padding: 20px; border-radius: 10px; margin-bottom: 20px; text-align: center; }
        .page-title h2 { color: #333; margin-bottom: 10px; }
        .page-title p { color: #666; }
        .algorithm-info { background: white; padding: 20px; border-radius: 10px; margin-bottom: 20px; }
        .algorithm-info h3 { color: #333; margin-bottom: 15px; }
        .algorithm-info .item { display: flex; justify-content: space-between; padding: 10px 0; border-bottom: 1px solid #eee; }
        .algorithm-info .item:last-child { border-bottom: none; }
        .match-list { background: white; padding: 30px; border-radius: 10px; }
        .match-list h3 { margin-bottom: 20px; }
        .match-item { display: flex; align-items: center; padding: 20px; border: 1px solid #eee; border-radius: 8px; margin-bottom: 15px; transition: all 0.3s; }
        .match-item:hover { border-color: #667eea; box-shadow: 0 2px 10px rgba(102,126,234,0.2); }
        .match-item .avatar { width: 60px; height: 60px; background: #667eea; border-radius: 50%; display: flex; align-items: center; justify-content: center; color: white; font-size: 24px; margin-right: 20px; }
        .match-item .info { flex: 1; }
        .match-item .name { font-size: 18px; font-weight: bold; color: #333; margin-bottom: 5px; }
        .match-item .detail { color: #666; font-size: 14px; margin-bottom: 5px; }
        .match-item .score { background: #667eea; color: white; padding: 5px 15px; border-radius: 20px; font-size: 14px; }
        .match-item .btn { padding: 8px 20px; background: #667eea; color: white; border: none; border-radius: 5px; cursor: pointer; margin-left: 15px; }
        .match-item .btn:hover { background: #5568d3; }
        .empty-state { text-align: center; padding: 50px; color: #666; }
        .loading { text-align: center; padding: 50px; color: #667eea; }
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
        <div class="page-title">
            <h2>🎯 智能匹配推荐</h2>
            <p>基于学科、时间、位置等多维度为您推荐最合适的学习搭子</p>
        </div>

        <div class="algorithm-info">
            <h3>匹配度计算规则</h3>
            <div class="item">
                <span>📚 学科匹配度</span>
                <span>占比 30%</span>
            </div>
            <div class="item">
                <span>⏰ 时间匹配度</span>
                <span>占比 30%</span>
            </div>
            <div class="item">
                <span>📍 位置匹配度</span>
                <span>占比 20%</span>
            </div>
            <div class="item">
                <span>⭐ 信誉度</span>
                <span>占比 20%</span>
            </div>
        </div>

        <div class="match-list">
            <h3>为您推荐</h3>
            <div id="matchContainer">
                <div class="loading">正在计算匹配度，请稍候...</div>
            </div>
        </div>
    </div>

    <script src="https://cdn.bootcdn.net/ajax/libs/jquery/3.6.4/jquery.min.js"></script>
    <script>
        $(document).ready(function() {
            loadRecommendations();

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

        function loadRecommendations() {
            $.ajax({
                url: 'match',
                type: 'POST',
                data: { action: 'recommend' },
                success: function(response) {
                    var result = JSON.parse(response);
                    if (result.code === 200) {
                        renderMatches(result.data);
                    } else {
                        $('#matchContainer').html('<div class="empty-state">' + result.message + '</div>');
                    }
                },
                error: function() {
                    $('#matchContainer').html('<div class="empty-state">加载失败，请刷新重试</div>');
                }
            });
        }

        function renderMatches(matches) {
            if (!matches || matches.length === 0) {
                $('#matchContainer').html('<div class="empty-state">暂无推荐，请先<a href="demands.jsp">发布学习需求</a>或完善个人信息</div>');
                return;
            }

            var html = '';
            matches.forEach(function(match) {
                var user = match.user;
                html += '<div class="match-item">';
                html += '<div class="avatar">' + (user.name ? user.name.charAt(0) : '?') + '</div>';
                html += '<div class="info">';
                html += '<div class="name">' + (user.name || '未知') + '</div>';
                html += '<div class="detail">';
                html += '学科：' + (user.subjectTags || '未知') + ' | ';
                html += '院系：' + (user.department || '未知');
                html += '</div>';
                html += '<div class="detail">';
                html += '学习偏好：' + (user.studyPreference || '暂无');
                html += '</div>';
                html += '</div>';
                html += '<div class="score">' + match.score.toFixed(1) + '%</div>';
                html += '<button class="btn" onclick="sendMatchRequest(' + user.userId + ')">发起匹配</button>';
                html += '</div>';
            });
            $('#matchContainer').html(html);
        }

        function sendMatchRequest(userId) {
            if (confirm('确定要向该用户发起匹配请求吗？')) {
                $.ajax({
                    url: 'match',
                    type: 'POST',
                    data: { action: 'sendRequest', receiverId: userId, message: '我想和你成为学习搭子！' },
                    success: function(response) {
                        var result = JSON.parse(response);
                        alert(result.message);
                    }
                });
            }
        }
    </script>
</body>
</html>
