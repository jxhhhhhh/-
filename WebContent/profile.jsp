<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.campus.studybuddy.model.User" %>
<%!
    String h(String s) {
        if (s == null) return "";
        return s.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;").replace("\"","&quot;").replace("'","&#39;");
    }
%>
<%
    User me = (User) session.getAttribute("user");
    if (me == null) { response.sendRedirect("login.jsp"); return; }
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>个人中心 · StudyBuddy</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Noto+Serif+SC:wght@400;600;700&family=Space+Mono:wght@400;700&display=swap" rel="stylesheet">
<style>
  :root{--ink:#1a1008;--paper:#f5f0e8;--warm:#e8dcc8;--accent:#c84b2a;--accent2:#2a7a5c;--gold:#d4a94a;--muted:#8a7a6a;--card:#faf7f2;--border:#d8cfc0;}
  *{margin:0;padding:0;box-sizing:border-box;}
  body{font-family:'Noto Serif SC',serif;background:var(--paper);color:var(--ink);min-height:100vh;}
  nav{display:flex;align-items:center;justify-content:space-between;padding:18px 48px;border-bottom:2px solid var(--ink);background:var(--paper);position:sticky;top:0;z-index:100;}
  .logo{font-family:'Space Mono',monospace;font-size:1.1rem;font-weight:700;letter-spacing:.05em;color:var(--ink);text-decoration:none;}
  .logo span{color:var(--accent);}
  nav ul{display:flex;gap:28px;list-style:none;align-items:center;}
  nav ul a{text-decoration:none;color:var(--ink);font-size:.88rem;letter-spacing:.04em;transition:color .2s;position:relative;}
  nav ul a::after{content:'';position:absolute;bottom:-3px;left:0;width:0;height:2px;background:var(--accent);transition:width .25s;}
  nav ul a:hover{color:var(--accent);}nav ul a:hover::after{width:100%;}
  nav ul a.active{color:var(--accent);}nav ul a.active::after{width:100%;}
  .nav-cta{background:var(--ink);color:var(--paper)!important;padding:7px 18px;border-radius:2px;font-size:.82rem!important;transition:background .2s!important;}
  .nav-cta:hover{background:var(--accent)!important;}.nav-cta::after{display:none!important;}
  .user-badge{font-family:'Space Mono',monospace;font-size:.75rem;color:var(--muted);letter-spacing:.04em;}

  .page{max-width:900px;margin:0 auto;padding:40px 48px;}

  /* PROFILE HERO */
  .profile-hero{display:flex;align-items:center;gap:28px;border:2px solid var(--ink);background:var(--card);padding:32px 36px;box-shadow:8px 8px 0 var(--ink);margin-bottom:32px;}
  .big-avatar{width:80px;height:80px;border-radius:50%;border:3px solid var(--ink);display:flex;align-items:center;justify-content:center;font-size:2rem;font-weight:700;color:var(--paper);flex-shrink:0;}
  .hero-info h2{font-size:1.5rem;font-weight:700;margin-bottom:4px;}
  .hero-info .dept{font-family:'Space Mono',monospace;font-size:.78rem;color:var(--muted);letter-spacing:.04em;}
  .stats-row{display:flex;gap:0;margin-left:auto;border:2px solid var(--ink);}
  .stat-box{padding:16px 28px;text-align:center;border-right:2px solid var(--ink);}
  .stat-box:last-child{border-right:none;}
  .stat-num{font-family:'Space Mono',monospace;font-size:1.6rem;font-weight:700;color:var(--accent);line-height:1;margin-bottom:4px;}
  .stat-label{font-size:.72rem;color:var(--muted);}

  /* SECTION */
  .section{border:2px solid var(--ink);background:var(--card);box-shadow:6px 6px 0 var(--border);margin-bottom:28px;}
  .section-head{padding:16px 28px;border-bottom:2px solid var(--ink);display:flex;align-items:center;gap:12px;}
  .section-head .eyebrow{font-family:'Space Mono',monospace;font-size:.68rem;letter-spacing:.12em;text-transform:uppercase;color:var(--muted);}
  .section-head h3{font-size:1.05rem;font-weight:700;}
  .section-body{padding:28px;}

  .form-grid{display:grid;grid-template-columns:1fr 1fr;gap:16px;}
  .form-group{margin-bottom:0;}
  .form-group.full{grid-column:1/-1;}
  .form-group label{display:block;font-size:.78rem;font-weight:700;letter-spacing:.06em;margin-bottom:7px;}
  .form-group input,.form-group select,.form-group textarea{
    width:100%;padding:10px 13px;border:2px solid var(--ink);background:var(--paper);
    font-family:'Noto Serif SC',serif;font-size:.88rem;color:var(--ink);
    outline:none;transition:box-shadow .2s;border-radius:2px;
  }
  .form-group input:focus,.form-group select:focus,.form-group textarea:focus{box-shadow:3px 3px 0 var(--ink);}
  .form-group input[readonly]{background:var(--warm);color:var(--muted);cursor:not-allowed;}
  .form-group textarea{resize:vertical;min-height:80px;}

  .tag-grid{display:flex;flex-wrap:wrap;gap:8px;}
  .tag-item input[type=checkbox]{display:none;}
  .tag-item label{font-family:'Space Mono',monospace;font-size:.72rem;padding:5px 13px;border:1.5px solid var(--ink);cursor:pointer;transition:all .15s;user-select:none;background:var(--paper);color:var(--ink);border-radius:2px;}
  .tag-item input:checked+label{background:var(--accent2);color:var(--paper);border-color:var(--accent2);}

  .btn-primary{
    padding:11px 32px;background:var(--ink);color:var(--paper);
    border:2px solid var(--ink);font-family:'Noto Serif SC',serif;
    font-size:.9rem;font-weight:700;cursor:pointer;
    transition:background .2s,color .2s;border-radius:2px;letter-spacing:.04em;margin-top:20px;
  }
  .btn-primary:hover{background:var(--accent);border-color:var(--accent);}
  .btn-primary.loading{opacity:.6;pointer-events:none;}


  .toast{position:fixed;bottom:24px;left:50%;transform:translateX(-50%);background:var(--ink);color:var(--paper);padding:10px 22px;font-size:.85rem;font-family:'Space Mono',monospace;z-index:999;opacity:0;transition:opacity .3s;pointer-events:none;border-radius:2px;}
  .toast.show{opacity:1;}


  /* 匹配请求 & 搭子列表 */
  .req-card{display:flex;align-items:center;gap:16px;padding:16px 28px;border-bottom:1px solid var(--border);transition:background .15s;}
  .req-card:last-child{border-bottom:none;}
  .req-card:hover{background:var(--warm);}
  .req-avatar{width:42px;height:42px;border-radius:50%;border:2px solid var(--ink);display:flex;align-items:center;justify-content:center;font-weight:700;color:var(--paper);font-size:.9rem;flex-shrink:0;}
  .req-info{flex:1;min-width:0;}
  .req-info strong{display:block;font-size:.88rem;margin-bottom:2px;}
  .req-info .dept{font-family:'Space Mono',monospace;font-size:.7rem;color:var(--muted);}
  .req-info .msg{font-size:.82rem;color:var(--muted);margin-top:4px;font-style:italic;}
  .req-status{font-family:'Space Mono',monospace;font-size:.7rem;padding:3px 10px;border-radius:2px;margin-left:8px;}
  .req-status.pending{background:var(--gold);color:var(--ink);}
  .req-status.accepted{background:var(--accent2);color:var(--paper);}
  .req-status.rejected{background:var(--muted);color:var(--paper);}
  .req-actions{display:flex;gap:6px;margin-left:8px;}
  .req-actions button{padding:6px 14px;font-family:'Noto Serif SC',serif;font-size:.78rem;font-weight:700;cursor:pointer;border:2px solid var(--ink);border-radius:2px;transition:all .15s;}
  .btn-accept{background:var(--accent2);color:var(--paper);border-color:var(--accent2);}
  .btn-accept:hover{background:#1e5a42;}
  .btn-reject{background:var(--paper);color:var(--ink);}
  .btn-reject:hover{background:var(--warm);}
  .buddy-card{display:flex;align-items:center;gap:16px;padding:16px 28px;border-bottom:1px solid var(--border);}
  .buddy-card:last-child{border-bottom:none;}
  .buddy-actions{display:flex;gap:6px;margin-left:auto;}
  .buddy-actions a,.buddy-actions button{padding:6px 14px;font-family:'Space Mono',monospace;font-size:.72rem;font-weight:700;cursor:pointer;border:1.5px solid var(--ink);border-radius:2px;text-decoration:none;transition:all .15s;background:var(--paper);color:var(--ink);}
  .buddy-actions a:hover,.buddy-actions button:hover{background:var(--ink);color:var(--paper);}
</style>
</head>
<body>
<nav>
  <a href="index.jsp" class="logo">Study<span>Buddy</span></a>
  <ul>
    <li><a href="index.jsp">首页</a></li>
    <li><a href="demands.jsp">需求广场</a></li>
    <li><a href="group.jsp">学习小组</a></li>
    <li><a href="match.jsp">智能匹配</a></li>
    <li><a href="chat.jsp">聊天</a></li>
    <li><a href="profile.jsp" class="active">我的</a></li>
    <li><span class="user-badge"><%= h(me.getName()) %></span></li>
    <li><a href="user?action=logout" class="nav-cta" onclick="doLogout(event)">退出</a></li>
  </ul>
</nav>

<div class="page">

  <!-- PROFILE HERO -->
  <div class="profile-hero">
    <div class="big-avatar" id="bigAvatar" style="background:#c84b2a"><%= me.getName() != null ? h(me.getName().substring(0,1)) : "?" %></div>
    <div class="hero-info">
      <h2 id="heroName"><%= h(me.getName()) %></h2>
      <div class="dept" id="heroDept"><%= me.getDepartment() != null ? h(me.getDepartment()) : "未填写院系" %></div>
    </div>
    <div class="stats-row">
      <div class="stat-box"><div class="stat-num" id="statDemand">—</div><div class="stat-label">我的需求</div></div>
      <div class="stat-box"><div class="stat-num" id="statMatch">—</div><div class="stat-label">已匹配</div></div>
      <div class="stat-box"><div class="stat-num" id="statRep"><%= String.format("%.1f", me.getReputation()) %></div><div class="stat-label">信誉度</div></div>
    </div>
  </div>

  <!-- BASIC INFO -->
  <div class="section">
    <div class="section-head">
      <div>
        <div class="eyebrow">Profile</div>
        <h3>编辑个人信息</h3>
      </div>
    </div>
    <div class="section-body">
      <form id="profileForm" novalidate>
        <div class="form-grid">
          <div class="form-group">
            <label>学号</label>
            <input type="text" id="username" value="<%= me.getUsername() %>" readonly>
          </div>
          <div class="form-group">
            <label>姓名</label>
            <input type="text" id="name" name="name" value="<%= me.getName() != null ? h(me.getName()) : "" %>">
          </div>
          <div class="form-group">
            <label>性别</label>
            <select id="gender" name="gender">
              <option value="">不填写</option>
              <option value="男" <%= "男".equals(me.getGender()) ? "selected" : "" %>>男</option>
              <option value="女" <%= "女".equals(me.getGender()) ? "selected" : "" %>>女</option>
            </select>
          </div>
          <div class="form-group">
            <label>手机号</label>
            <input type="text" id="phone" name="phone" value="<%= me.getPhone() != null ? h(me.getPhone()) : "" %>">
          </div>
          <div class="form-group">
            <label>院系</label>
            <input type="text" id="department" name="department" value="<%= me.getDepartment() != null ? h(me.getDepartment()) : "" %>">
          </div>
          <div class="form-group">
            <label>年级</label>
            <input type="text" id="grade" name="grade" value="<%= me.getGrade() != null ? h(me.getGrade()) : "" %>">
          </div>
          <div class="form-group full">
            <label>学科标签</label>
            <div class="tag-grid" id="tagGrid">
              <% String[] allTags={"Java","Python","算法","数据结构","机器学习","深度学习","数学","英语","物理","竞赛","考研","秋招"};
                 String existTags = me.getSubjectTags() != null ? me.getSubjectTags() : "";
                 for(int i=0;i<allTags.length;i++){
                   String t=allTags[i];
                   boolean checked=existTags.contains(t); %>
              <div class="tag-item">
                <input type="checkbox" id="tag_<%= i %>" value="<%= t %>" <%= checked?"checked":"" %>>
                <label for="tag_<%= i %>"><%= t %></label>
              </div>
              <% } %>
            </div>
            <input type="hidden" id="subjectTags" name="subjectTags" value="<%= existTags %>">
          </div>
          <div class="form-group full">
            <label>学习偏好</label>
            <textarea id="studyPreference" name="studyPreference"><%= me.getStudyPreference() != null ? h(me.getStudyPreference()) : "" %></textarea>
          </div>
        </div>
        <button type="submit" class="btn-primary" id="saveBtn">保存修改</button>
      </form>
    </div>
  </div>

  <!-- MY DEMANDS -->
  <div class="section">
    <div class="section-head">
      <div>
        <div class="eyebrow">My Demands</div>
        <h3>我发布的需求</h3>
      </div>
      <a href="publish.jsp" style="font-family:'Space Mono',monospace;font-size:.78rem;color:var(--accent);text-decoration:none;font-weight:700;margin-left:auto;">＋ 发布新需求</a>
    </div>
    <div class="section-body" style="padding:0;">
      <div id="myDemandsList" style="padding:20px 28px;color:var(--muted);font-size:.85rem;">加载中…</div>
    </div>
  </div>

  <!-- 匹配请求（收到的） -->
  <div class="section">
    <div class="section-head">
      <div>
        <div class="eyebrow">Match Requests</div>
        <h3>收到的匹配请求 <span id="reqCount" style="font-size:.75rem;color:var(--accent);font-family:'Space Mono',monospace;"></span></h3>
      </div>
    </div>
    <div class="section-body" style="padding:0;">
      <div id="receivedReqs" style="padding:20px 28px;color:var(--muted);font-size:.85rem;">加载中…</div>
    </div>
  </div>

  <!-- 发出的匹配请求 -->
  <div class="section">
    <div class="section-head">
      <div>
        <div class="eyebrow">Sent Requests</div>
        <h3>发出的匹配请求 <span id="sentReqCount" style="font-size:.75rem;color:var(--accent);font-family:'Space Mono',monospace;"></span></h3>
      </div>
    </div>
    <div class="section-body" style="padding:0;">
      <div id="sentReqs" style="padding:20px 28px;color:var(--muted);font-size:.85rem;">加载中…</div>
    </div>
  </div>

  <!-- 我的搭子 -->
  <div class="section">
    <div class="section-head">
      <div>
        <div class="eyebrow">My Study Buddies</div>
        <h3>我的学习搭子 <span id="buddyCount" style="font-size:.75rem;color:var(--accent);font-family:'Space Mono',monospace;"></span></h3>
      </div>
    </div>
    <div class="section-body" style="padding:0;">
      <div id="buddyList" style="padding:20px 28px;color:var(--muted);font-size:.85rem;">加载中…</div>
    </div>
  </div>

  <!-- 我收到的评价 -->
  <div class="section">
    <div class="section-head">
      <div>
        <div class="eyebrow">Ratings Received</div>
        <h3>收到的评价 <span id="ratingCount" style="font-size:.75rem;color:var(--accent);font-family:'Space Mono',monospace;"></span></h3>
      </div>
    </div>
    <div class="section-body" style="padding:0;">
      <div id="receivedRatings" style="padding:20px 28px;color:var(--muted);font-size:.85rem;">加载中…</div>
    </div>
  </div>

</div>

<div id="logoutModal" style="display:none;position:fixed;inset:0;background:rgba(26,16,8,.55);z-index:2000;align-items:center;justify-content:center;">
  <div style="background:var(--paper);border:2px solid var(--ink);box-shadow:8px 8px 0 var(--ink);padding:40px 48px;text-align:center;min-width:280px;">
    <div style="font-family:'Space Mono',monospace;font-size:.72rem;letter-spacing:.12em;color:var(--muted);margin-bottom:10px;">GOODBYE</div>
    <div style="font-size:1.15rem;font-weight:700;margin-bottom:6px;">已退出登录</div>
    <div style="font-size:.85rem;color:var(--muted);">正在返回首页…</div>
  </div>
</div>

<div class="toast" id="toast"></div>

<!-- RATING MODAL -->
<div id="ratingModal" class="rating-overlay">
  <div class="rating-dialog">
    <!-- 头部 -->
    <div class="rating-header">
      <div class="rating-eyebrow">RATE BUDDY</div>
      <h3>评价学习搭子</h3>
      <div class="rating-target-name" id="ratingName"></div>
    </div>

    <!-- 星星评分区 -->
    <div class="rating-stars-section">
      <div class="rating-stars-label">你对这次学习体验的评分</div>
      <div class="rating-stars-wrap" id="ratingStarsWrap">
        <span class="rating-star" data-v="1">★</span>
        <span class="rating-star" data-v="2">★</span>
        <span class="rating-star" data-v="3">★</span>
        <span class="rating-star" data-v="4">★</span>
        <span class="rating-star active" data-v="5">★</span>
      </div>
      <div class="rating-score-text" id="ratingScoreText">非常满意</div>
      <input type="hidden" id="ratingScore" value="5">
    </div>

    <!-- 快捷标签 -->
    <div class="rating-tags-section">
      <div class="rating-tags-label">快速评价（可选，点击选择）</div>
      <div class="rating-tags" id="ratingTags">
        <span class="rating-tag" data-v="讲解清晰，收获很大">👍 讲解清晰</span>
        <span class="rating-tag" data-v="时间观念强，准时到场">⏰ 准时守约</span>
        <span class="rating-tag" data-v="学习态度认真，互相督促">📚 认真自律</span>
        <span class="rating-tag" data-v="沟通顺畅，配合默契">💬 沟通顺畅</span>
        <span class="rating-tag" data-v="很有耐心，值得推荐">🌟 耐心推荐</span>
        <span class="rating-tag" data-v="积极主动，带动学习">🔥 积极主动</span>
      </div>
    </div>

    <!-- 评价内容 -->
    <div class="rating-content-section">
      <div class="rating-content-label">详细评价（可选）</div>
      <textarea id="ratingContent" placeholder="说说你和这位搭子的学习体验，帮助其他同学做出更好的选择…" rows="3"></textarea>
      <div class="rating-char-count"><span id="ratingCharCount">0</span> / 500</div>
    </div>

    <!-- 底部按钮 -->
    <div class="rating-actions">
      <button class="rating-btn-cancel" onclick="closeRatingModal()">取消</button>
      <button class="rating-btn-submit" id="ratingSubmitBtn" onclick="submitRating()">提交评价</button>
    </div>
  </div>
</div>

<style>
/* ── 评价弹窗样式 ── */
.rating-overlay{display:none;position:fixed;inset:0;background:rgba(26,16,8,.6);z-index:2000;align-items:center;justify-content:center;backdrop-filter:blur(2px);}
.rating-overlay.show{display:flex;}
.rating-dialog{background:var(--paper);border:2px solid var(--ink);box-shadow:12px 12px 0 var(--ink);width:min(480px,94vw);max-height:90vh;overflow-y:auto;animation:ratingIn .3s ease;}
@keyframes ratingIn{from{opacity:0;transform:translateY(20px) scale(.97)}to{opacity:1;transform:none}}
.rating-header{padding:28px 32px 20px;border-bottom:2px solid var(--ink);text-align:center;}
.rating-eyebrow{font-family:'Space Mono',monospace;font-size:.68rem;letter-spacing:.14em;text-transform:uppercase;color:var(--accent);margin-bottom:8px;}
.rating-header h3{font-size:1.3rem;font-weight:700;margin-bottom:6px;}
.rating-target-name{font-size:.95rem;color:var(--accent2);font-weight:700;}

.rating-stars-section{padding:28px 32px 20px;text-align:center;border-bottom:1px solid var(--border);}
.rating-stars-label{font-size:.78rem;color:var(--muted);margin-bottom:14px;}
.rating-stars-wrap{display:inline-flex;gap:8px;margin-bottom:10px;}
.rating-star{font-size:2.4rem;cursor:pointer;color:var(--border);transition:all .2s;user-select:none;line-height:1;}
.rating-star:hover,.rating-star.hover{color:var(--gold);transform:scale(1.15);}
.rating-star.active{color:var(--gold);text-shadow:0 0 12px rgba(212,169,74,.35);}
.rating-score-text{font-size:.85rem;color:var(--muted);font-family:'Space Mono',monospace;min-height:1.2em;}

.rating-tags-section{padding:16px 32px;border-bottom:1px solid var(--border);}
.rating-tags-label{font-size:.72rem;color:var(--muted);margin-bottom:10px;}
.rating-tags{display:flex;flex-wrap:wrap;gap:8px;}
.rating-tag{font-size:.75rem;padding:6px 14px;border:1.5px solid var(--border);border-radius:100px;cursor:pointer;transition:all .15s;user-select:none;color:var(--muted);}
.rating-tag:hover{border-color:var(--accent2);color:var(--accent2);background:rgba(42,122,92,.06);}
.rating-tag.active{border-color:var(--accent2);background:var(--accent2);color:var(--paper);}

.rating-content-section{padding:16px 32px 20px;}
.rating-content-label{font-size:.78rem;font-weight:700;margin-bottom:8px;}
.rating-content-section textarea{width:100%;padding:12px 14px;border:2px solid var(--ink);background:var(--card);font-family:'Noto Serif SC',serif;font-size:.88rem;color:var(--ink);resize:vertical;min-height:72px;outline:none;border-radius:2px;transition:border-color .2s;}
.rating-content-section textarea:focus{border-color:var(--accent);}
.rating-char-count{text-align:right;font-size:.68rem;color:var(--muted);font-family:'Space Mono',monospace;margin-top:4px;}

.rating-actions{display:flex;gap:10px;padding:16px 32px 28px;}
.rating-btn-cancel{flex:1;padding:12px;font-family:'Noto Serif SC',serif;font-size:.9rem;font-weight:700;cursor:pointer;border:2px solid var(--ink);border-radius:2px;background:var(--paper);color:var(--ink);transition:all .15s;}
.rating-btn-cancel:hover{background:var(--warm);}
.rating-btn-submit{flex:2;padding:12px;font-family:'Noto Serif SC',serif;font-size:.9rem;font-weight:700;cursor:pointer;border:2px solid var(--accent);border-radius:2px;background:var(--accent);color:var(--paper);transition:all .15s;}
.rating-btn-submit:hover{background:#a83d20;border-color:#a83d20;}
.rating-btn-submit:disabled{opacity:.5;cursor:not-allowed;}
</style>

<script>
  // HTML转义函数
  function esc(s){if(!s)return'';var d=document.createElement('div');d.appendChild(document.createTextNode(s));return d.innerHTML;}

  function doLogout(e) {
    e.preventDefault();
    fetch('user', {method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'action=logout'})
      .finally(function() {
        var m = document.getElementById('logoutModal');
        m.style.display = 'flex';
        setTimeout(function() { window.location.href = 'index.jsp'; }, 1500);
      });
  }

  // 同步 tag 选择
  document.getElementById('tagGrid').addEventListener('change',function(){
    document.getElementById('subjectTags').value=Array.from(document.querySelectorAll('#tagGrid input:checked')).map(function(e){return e.value;}).join(',');
  });

  function showToast(m,ok){
    var t=document.getElementById('toast');
    t.textContent=m;t.style.background=ok===false?'#c84b2a':'#1a1008';
    t.classList.add('show');setTimeout(function(){t.classList.remove('show');},2500);
  }

  // 保存个人信息
  document.getElementById('profileForm').addEventListener('submit',function(e){
    e.preventDefault();
    var btn=document.getElementById('saveBtn');btn.textContent='保存中…';btn.classList.add('loading');
    fetch('user',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:new URLSearchParams({
      action:'update',
      name:document.getElementById('name').value.trim(),
      gender:document.getElementById('gender').value,
      phone:document.getElementById('phone').value.trim(),
      department:document.getElementById('department').value.trim(),
      grade:document.getElementById('grade').value.trim(),
      subjectTags:document.getElementById('subjectTags').value,
      studyPreference:document.getElementById('studyPreference').value.trim()
    }).toString()})
    .then(function(r){return r.json();})
    .then(function(d){
      showToast(d.code===200?'✓ 保存成功':d.message||'保存失败',d.code===200);
      btn.textContent='保存修改';btn.classList.remove('loading');
      if(d.code===200){
        var n=document.getElementById('name').value.trim();
        document.getElementById('heroName').textContent=n;
        document.getElementById('heroDept').textContent=document.getElementById('department').value.trim()||'未填写院系';
      }
    })
    .catch(function(){showToast('网络请求失败',false);btn.textContent='保存修改';btn.classList.remove('loading');});
  });

  // 加载统计数据 + 我的需求列表
  fetch('demand',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=myDemands'})
  .then(function(r){return r.json();})
  .then(function(d){
    var list=d.code===200&&d.data?d.data:[];
    document.getElementById('statDemand').textContent=list.length;
    var el=document.getElementById('myDemandsList');
    if(!list.length){el.innerHTML='<div style="padding:20px 0;color:var(--muted);">还没有发布过需求，<a href="publish.jsp" style="color:var(--accent);font-weight:700;">去发布</a></div>';return;}
    var html='<table style="width:100%;border-collapse:collapse;">';
    html+='<thead><tr style="border-bottom:2px solid var(--ink);font-family:\'Space Mono\',monospace;font-size:.7rem;letter-spacing:.08em;color:var(--muted);">';
    html+='<th style="padding:10px 28px;text-align:left;">类型</th><th style="padding:10px;text-align:left;">标签</th>';
    html+='<th style="padding:10px;text-align:left;">目标</th><th style="padding:10px;text-align:left;">时间</th>';
    html+='<th style="padding:10px;text-align:left;">状态</th><th style="padding:10px;text-align:center;">操作</th></tr></thead><tbody>';
    list.forEach(function(d){
      var statusMap={pending:['招募中','var(--accent2)'],matched:['已匹配','var(--gold)'],expired:['已过期','var(--muted)']};
      var st=statusMap[d.status]||['已关闭','var(--muted)'];
      var statusColor=st[1];
      var statusText=st[0];
      html+='<tr style="border-bottom:1px solid var(--border);">';
      html+='<td style="padding:12px 28px;font-size:.82rem;">'+( d.category||'—')+'</td>';
      html+='<td style="padding:12px 10px;font-size:.82rem;font-family:\'Space Mono\',monospace;color:var(--accent2);">'+(d.subjectTag||'—')+'</td>';
      html+='<td style="padding:12px 10px;font-size:.82rem;max-width:200px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title="'+(d.goal||'')+'">'+(d.goal||'—')+'</td>';
      html+='<td style="padding:12px 10px;font-size:.78rem;color:var(--muted);">'+(d.schedule||'—')+'</td>';
      html+='<td style="padding:12px 10px;font-size:.78rem;font-family:\'Space Mono\',monospace;color:'+statusColor+';">'+statusText+'</td>';
      html+='<td style="padding:12px 10px;text-align:center;">';
      html+='<button onclick="deleteDemand('+d.demandId+')" style="font-size:.75rem;padding:4px 10px;border:1.5px solid var(--accent);color:var(--accent);background:transparent;cursor:pointer;border-radius:2px;">删除</button>';
      html+='</td></tr>';
    });
    html+='</tbody></table>';
    el.innerHTML=html;
    el.style.padding='0';
  }).catch(function(){document.getElementById('myDemandsList').textContent='加载失败';});

  function deleteDemand(did){
    if(!confirm('确定删除这条需求吗？'))return;
    fetch('demand',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=delete&demandId='+did})
    .then(function(r){return r.json();})
    .then(function(d){
      showToast(d.message||'已删除',d.code===200);
      if(d.code===200){
        // AJAX 刷新需求列表
        fetch('demand',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=myDemands'})
        .then(function(r){return r.json();}).then(function(d2){
          var list=d2.code===200&&d2.data?d2.data:[];
          document.getElementById('statDemand').textContent=list.length;
          // 重新渲染表格（复用上面的逻辑）
          var el=document.getElementById('myDemandsList');
          if(!list.length){el.innerHTML='<div style="padding:20px 0;color:var(--muted);">还没有发布过需求，<a href="publish.jsp" style="color:var(--accent);font-weight:700;">去发布</a></div>';return;}
          var html='<table style="width:100%;border-collapse:collapse;">';
          html+='<thead><tr style="border-bottom:2px solid var(--ink);font-family:\'Space Mono\',monospace;font-size:.7rem;letter-spacing:.08em;color:var(--muted);">';
          html+='<th style="padding:10px 28px;text-align:left;">类型</th><th style="padding:10px;text-align:left;">标签</th>';
          html+='<th style="padding:10px;text-align:left;">目标</th><th style="padding:10px;text-align:left;">时间</th>';
          html+='<th style="padding:10px;text-align:left;">状态</th><th style="padding:10px;text-align:center;">操作</th></tr></thead><tbody>';
          list.forEach(function(d){
            var statusMap={pending:['招募中','var(--accent2)'],matched:['已匹配','var(--gold)']};
            var st=statusMap[d.status]||['已关闭','var(--muted)'];
            html+='<tr style="border-bottom:1px solid var(--border);">';
            html+='<td style="padding:12px 28px;font-size:.82rem;">'+(d.category||'—')+'</td>';
            html+='<td style="padding:12px 10px;font-size:.82rem;font-family:\'Space Mono\',monospace;color:var(--accent2);">'+(d.subjectTag||'—')+'</td>';
            html+='<td style="padding:12px 10px;font-size:.82rem;max-width:200px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title="'+(d.goal||'')+'">'+(d.goal||'—')+'</td>';
            html+='<td style="padding:12px 10px;font-size:.78rem;color:var(--muted);">'+(d.schedule||'—')+'</td>';
            html+='<td style="padding:12px 10px;font-size:.78rem;font-family:\'Space Mono\',monospace;color:'+st[1]+';">'+st[0]+'</td>';
            html+='<td style="padding:12px 10px;text-align:center;"><button onclick="deleteDemand('+d.demandId+')" style="font-size:.75rem;padding:4px 10px;border:1.5px solid var(--accent);color:var(--accent);background:transparent;cursor:pointer;border-radius:2px;">删除</button></td></tr>';
          });
          html+='</tbody></table>';
          el.innerHTML=html;el.style.padding='0';
        });
      }
    }).catch(function(){showToast('删除失败',false);});
  }

  fetch('match',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=recommend'})
  .then(function(r){return r.json();})
  .then(function(d){
    // statMatch 在下面用搭子数量更新
  }).catch(function(){});

  // ——— 匹配请求 ———
  function loadRequests(){
    fetch('match',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=myRequests'})
    .then(function(r){return r.json();})
    .then(function(d){
      if(d.code!==200)return;
      var received=d.data.received||[];
      var sent=d.data.sent||[];
      var colors=['#c84b2a','#2a7a5c','#d4a94a','#5c4a8a','#2a5c7a','#7a2a5c'];

      // 收到的请求
      var el=document.getElementById('receivedReqs');
      var pending=received.filter(function(r){return r.status==='pending';});
      document.getElementById('reqCount').textContent=pending.length?'('+pending.length+'条待处理)':'';
      if(!received.length){el.innerHTML='<div style="padding:20px 0;color:var(--muted);">暂无匹配请求</div>';}
      else{
        var html='';
        received.forEach(function(r){
          var name=r.senderName||'同学';var col=colors[(name||'?').charCodeAt(0)%colors.length];
          html+='<div class="req-card"><div class="req-avatar" style="background:'+col+'">'+name.charAt(0)+'</div><div class="req-info">';
          html+='<strong>'+name+(r.senderDept?' <span style="font-weight:400;color:var(--muted);font-size:.75rem;">· '+r.senderDept+'</span>':'')+'</strong>';
          if(r.message)html+='<div class="msg">「'+r.message+'」</div>';
          html+='</div>';
          if(r.status==='pending'){html+='<div class="req-actions"><button class="btn-accept" onclick="acceptReq('+r.requestId+')">✓ 接受</button><button class="btn-reject" onclick="rejectReq('+r.requestId+')">✗ 拒绝</button></div>';}
          else{var cls=r.status==='accepted'?'accepted':'rejected';var txt=r.status==='accepted'?'已接受':'已拒绝';html+='<span class="req-status '+cls+'">'+txt+'</span>';}
          html+='</div>';
        });
        el.innerHTML=html;el.style.padding='0';
      }

      // 发出的请求
      var sel=document.getElementById('sentReqs');
      var sentPending=sent.filter(function(r){return r.status==='pending';});
      document.getElementById('sentReqCount').textContent=sentPending.length?'('+sentPending.length+'条待处理)':'';
      if(!sent.length){sel.innerHTML='<div style="padding:20px 0;color:var(--muted);">暂无发出的请求</div>';}
      else{
        var shtml='';
        sent.forEach(function(r){
          var name=r.receiverName||'同学';var col=colors[(name||'?').charCodeAt(0)%colors.length];
          shtml+='<div class="req-card"><div class="req-avatar" style="background:'+col+'">'+name.charAt(0)+'</div><div class="req-info">';
          shtml+='<strong>'+name+(r.receiverDept?' <span style="font-weight:400;color:var(--muted);font-size:.75rem;">· '+r.receiverDept+'</span>':'')+'</strong>';
          if(r.message)shtml+='<div class="msg">「'+r.message+'」</div>';
          shtml+='</div>';
          var cls=r.status==='pending'?'pending':r.status==='accepted'?'accepted':'rejected';
          var txt=r.status==='pending'?'等待回应':r.status==='accepted'?'已接受':'已拒绝';
          shtml+='<span class="req-status '+cls+'">'+txt+'</span></div>';
        });
        sel.innerHTML=shtml;sel.style.padding='0';
      }
    }).catch(function(){document.getElementById('receivedReqs').textContent='加载失败';});
  }

  function acceptReq(rid){
    fetch('match',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=accept&requestId='+rid})
    .then(function(r){return r.json();}).then(function(d){
      showToast(d.message||'操作成功',d.code===200);
      if(d.code===200){loadRequests();loadBuddies();}
    }).catch(function(){showToast('操作失败',false);});
  }

  function rejectReq(rid){
    if(!confirm('确定拒绝这条匹配请求吗？'))return;
    fetch('match',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=reject&requestId='+rid})
    .then(function(r){return r.json();}).then(function(d){
      showToast(d.message||'已拒绝',d.code===200);
      if(d.code===200)loadRequests();
    }).catch(function(){showToast('操作失败',false);});
  }

  // ——— 我的搭子 ———
  function loadBuddies(){
    fetch('chat',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=myPartners'})
    .then(function(r){return r.json();})
    .then(function(d){
      var list=d.code===200&&d.data?d.data:[];
      document.getElementById('buddyCount').textContent=list.length?'('+list.length+'人)':'';
      document.getElementById('statMatch').textContent=list.length;
      var el=document.getElementById('buddyList');
      if(!list.length){el.innerHTML='<div style="padding:20px 0;color:var(--muted);">还没有匹配成功的学习搭子，去<a href="match.jsp" style="color:var(--accent);font-weight:700;">智能匹配</a>看看吧</div>';return;}
      var colors=['#c84b2a','#2a7a5c','#d4a94a','#5c4a8a','#2a5c7a','#7a2a5c'];
      var html='';
      list.forEach(function(u){
        var name=u.name||'同学';
        var col=colors[(name||'?').charCodeAt(0)%colors.length];
        html+='<div class="buddy-card">';
        html+='<div class="req-avatar" style="background:'+col+'">'+name.charAt(0)+'</div>';
        html+='<div class="req-info">';
        html+='<strong>'+name+'</strong>';
        html+='<div class="dept">'+(u.department||'')+(u.grade?' · '+u.grade:'')+' · 信誉度 '+(u.reputation||5).toFixed(1)+'</div>';
        if(u.subjectTags)html+='<div class="dept" style="margin-top:2px;color:var(--accent2);">'+u.subjectTags+'</div>';
        html+='</div>';
        html+='<div class="buddy-actions">';
        html+='<a href="chat.jsp?receiverId='+u.userId+'">💬 聊天</a>';
        html+='<button onclick="rateBuddy('+u.userId+',this.dataset.name)" data-name="'+esc(name)+'">⭐ 评价</button>';
        html+='</div></div>';
      });
      el.innerHTML=html;
      el.style.padding='0';
    }).catch(function(){document.getElementById('buddyList').textContent='加载失败';});
  }

  // ——— 评价弹窗（模态框） ———
  var ratingTarget={uid:0,name:''};
  var ratingScoreTexts=['','很差，体验不佳','一般，有待改进','还行，基本满意','很好，收获较大','非常满意，强烈推荐'];

  function rateBuddy(uid,name){
    ratingTarget={uid:uid,name:name};
    document.getElementById('ratingName').textContent='评价 '+name;
    document.getElementById('ratingScore').value='5';
    document.getElementById('ratingContent').value='';
    document.getElementById('ratingCharCount').textContent='0';
    ratingCustomText='';
    updateStars(5);
    // 清除快捷标签选中
    document.querySelectorAll('.rating-tag').forEach(function(t){t.classList.remove('active');});
    document.getElementById('ratingModal').classList.add('show');
  }
  function closeRatingModal(){
    document.getElementById('ratingModal').classList.remove('show');
  }
  // 点击遮罩关闭
  document.getElementById('ratingModal').addEventListener('click',function(e){
    if(e.target===this)closeRatingModal();
  });

  function updateStars(n){
    document.querySelectorAll('.rating-star').forEach(function(s){
      var v=parseInt(s.dataset.v);
      s.classList.toggle('active',v<=n);
      s.classList.remove('hover');
    });
    document.getElementById('ratingScoreText').textContent=ratingScoreTexts[n]||'';
  }

  // 星星点击
  document.getElementById('ratingStarsWrap').addEventListener('click',function(e){
    var s=e.target.closest('.rating-star');if(!s)return;
    var v=parseInt(s.dataset.v);
    document.getElementById('ratingScore').value=v;
    updateStars(v);
  });
  // 星星悬停预览
  document.getElementById('ratingStarsWrap').addEventListener('mouseover',function(e){
    var s=e.target.closest('.rating-star');if(!s)return;
    var v=parseInt(s.dataset.v);
    document.querySelectorAll('.rating-star').forEach(function(el){
      el.classList.toggle('hover',parseInt(el.dataset.v)<=v);
    });
  });
  document.getElementById('ratingStarsWrap').addEventListener('mouseout',function(){
    document.querySelectorAll('.rating-star').forEach(function(el){el.classList.remove('hover');});
  });

  // 快捷标签点击 — 追加到自定义文字之后，不覆盖
  var ratingCustomText='';
  document.getElementById('ratingTags').addEventListener('click',function(e){
    var t=e.target.closest('.rating-tag');if(!t)return;
    t.classList.toggle('active');
    var selected=Array.from(document.querySelectorAll('.rating-tag.active')).map(function(el){return el.dataset.v;});
    var contentEl=document.getElementById('ratingContent');
    // 拼接：自定义文字 + 标签（用分号分隔）
    var parts=[];
    if(ratingCustomText)parts.push(ratingCustomText);
    if(selected.length)parts.push(selected.join('，'));
    contentEl.value=parts.join('；');
    document.getElementById('ratingCharCount').textContent=contentEl.value.length;
  });

  // 字数统计 + 同步自定义文字
  document.getElementById('ratingContent').addEventListener('input',function(){
    ratingCustomText=this.value;
    var len=this.value.length;
    document.getElementById('ratingCharCount').textContent=len;
    if(len>500){this.value=this.value.substring(0,500);ratingCustomText=this.value;}
  });

  function submitRating(){
    var score=parseInt(document.getElementById('ratingScore').value);
    var content=document.getElementById('ratingContent').value.trim();
    if(isNaN(score)||score<1||score>5){showToast('请选择评分',false);return;}
    var btn=document.getElementById('ratingSubmitBtn');
    btn.textContent='提交中…';btn.disabled=true;
    fetch('rating',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},
      body:'action=submit&ratedId='+ratingTarget.uid+'&score='+score+'&content='+encodeURIComponent(content)})
    .then(function(r){return r.json();}).then(function(d){
      showToast(d.message||'评价成功',d.code===200);
      if(d.code===200){closeRatingModal();loadRatings();}
      btn.textContent='提交评价';btn.disabled=false;
    }).catch(function(){showToast('评价失败',false);btn.textContent='提交评价';btn.disabled=false;});
  }

  // ——— 我收到的评价 ———
  function loadRatings(){
    fetch('rating',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=myRatings'})
    .then(function(r){return r.json();})
    .then(function(d){
      if(d.code!==200)return;
      var received=d.data.received||[];
      var el=document.getElementById('receivedRatings');
      document.getElementById('ratingCount').textContent=received.length?'('+received.length+'条)':'';
      if(!received.length){el.innerHTML='<div style="padding:20px 0;color:var(--muted);">暂无收到的评价</div>';return;}
      var html='';
      received.forEach(function(r){
        var name=r.rater?r.rater.name:'匿名用户';
        var dept=r.rater&&r.rater.department?r.rater.department:'';
        var grade=r.rater&&r.rater.grade?' · '+r.rater.grade:'';
        var stars='';for(var i=1;i<=5;i++){stars+=i<=r.score?'★':'☆';}
        var time=r.createTime?new Date(r.createTime).toLocaleDateString('zh-CN'):'';
        html+='<div style="padding:14px 28px;border-bottom:1px solid var(--border);">';
        html+='<div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:6px;">';
        html+='<div><strong style="font-size:.88rem;">'+esc(name)+'</strong>';
        html+='<span style="font-size:.72rem;color:var(--muted);margin-left:8px;font-family:\'Space Mono\',monospace;">'+esc(dept+grade)+'</span></div>';
        html+='<span style="font-size:.7rem;color:var(--muted);font-family:\'Space Mono\',monospace;">'+time+'</span></div>';
        html+='<div style="color:var(--gold);font-size:1.1rem;letter-spacing:2px;margin-bottom:4px;">'+stars+' <span style="font-size:.75rem;color:var(--muted);font-family:\'Space Mono\',monospace;">'+r.score+'.0</span></div>';
        if(r.content)html+='<div style="font-size:.85rem;color:var(--ink);line-height:1.6;">'+esc(r.content)+'</div>';
        html+='</div>';
      });
      el.innerHTML=html;el.style.padding='0';
    }).catch(function(){document.getElementById('receivedRatings').textContent='加载失败';});
  }

  loadRequests();
  loadBuddies();
  loadRatings();
</script>
</body>
</html>
