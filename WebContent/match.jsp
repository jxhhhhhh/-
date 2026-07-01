<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.campus.studybuddy.model.User" %>
<%! String h(String s){if(s==null)return"";return s.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;").replace("\"","&quot;").replace("'","&#39;");} %>
<%
    User me = (User) session.getAttribute("user");
    if (me == null) { response.sendRedirect("login.jsp"); return; }
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>智能匹配 · StudyBuddy</title>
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

  .page{max-width:1200px;margin:0 auto;padding:40px 48px;}

  /* HEADER */
  .page-header{border-bottom:2px solid var(--ink);padding-bottom:20px;margin-bottom:32px;display:grid;grid-template-columns:1fr auto;align-items:end;gap:24px;}
  .page-header h2{font-size:2rem;font-weight:700;letter-spacing:-.02em;}
  .page-header .sub{font-family:'Space Mono',monospace;font-size:.72rem;color:var(--muted);letter-spacing:.08em;margin-top:4px;}

  /* ALGO STRIP — 6维度 */
  .algo-strip{display:grid;grid-template-columns:repeat(6,1fr);border:2px solid var(--ink);margin-bottom:32px;}
  .algo-item{padding:16px 12px;border-right:2px solid var(--ink);text-align:center;}
  .algo-item:last-child{border-right:none;}
  .algo-item:hover{background:var(--warm);}
  .algo-num{font-family:'Space Mono',monospace;font-size:1.4rem;font-weight:700;color:var(--accent);line-height:1;margin-bottom:4px;}
  .algo-label{font-size:.72rem;color:var(--muted);}

  /* MATCH GRID */
  .match-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(360px,1fr));gap:0;border-top:2px solid var(--ink);border-left:2px solid var(--ink);}
  .match-card{background:var(--card);border-right:2px solid var(--ink);border-bottom:2px solid var(--ink);padding:28px 30px;transition:background .2s;}
  .match-card:hover{background:var(--warm);}
  .mc-top{display:flex;align-items:center;gap:14px;margin-bottom:16px;}
  .mc-avatar{width:48px;height:48px;border-radius:50%;border:2px solid var(--ink);display:flex;align-items:center;justify-content:center;font-weight:700;color:var(--paper);font-size:1.1rem;flex-shrink:0;}
  .mc-info strong{display:block;font-size:.95rem;font-weight:700;margin-bottom:2px;}
  .mc-info span{font-size:.75rem;color:var(--muted);font-family:'Space Mono',monospace;}
  .mc-score-badge{margin-left:auto;font-family:'Space Mono',monospace;font-size:1.1rem;font-weight:700;}
  .mc-score-badge.high{color:var(--accent2);}
  .mc-score-badge.mid{color:var(--gold);}
  .mc-score-badge.low{color:var(--accent);}
  .mc-tags{display:flex;gap:6px;flex-wrap:wrap;margin-bottom:12px;}
  .mc-tag{font-family:'Space Mono',monospace;font-size:.68rem;padding:3px 10px;border:1.5px solid var(--accent2);color:var(--accent2);border-radius:2px;}
  .mc-pref{font-size:.82rem;color:var(--muted);line-height:1.6;margin-bottom:14px;}

  /* 匹配度进度条 */
  .bar-wrap{margin-bottom:16px;}
  .bar-label{display:flex;justify-content:space-between;font-family:'Space Mono',monospace;font-size:.68rem;color:var(--muted);margin-bottom:5px;}
  .bar-track{height:5px;background:var(--border);}
  .bar-fill{height:100%;transition:width .8s ease;}
  .bar-fill.high{background:var(--accent2);}
  .bar-fill.mid{background:var(--gold);}
  .bar-fill.low{background:var(--accent);}

  /* 各维度分数明细 */
  .score-details{display:none;margin-bottom:16px;padding:12px 0;border-top:1px solid var(--border);}
  .score-details.show{display:block;}
  .score-row{display:flex;align-items:center;gap:8px;margin-bottom:8px;}
  .score-row:last-child{margin-bottom:0;}
  .score-label{font-size:.72rem;color:var(--muted);width:70px;flex-shrink:0;}
  .score-bar-track{flex:1;height:4px;background:var(--border);}
  .score-bar-fill{height:100%;background:var(--accent2);transition:width .6s ease;}
  .score-val{font-family:'Space Mono',monospace;font-size:.7rem;color:var(--muted);width:35px;text-align:right;}

  .mc-actions{display:flex;gap:8px;align-items:center;}
  .btn-match{flex:1;padding:9px;border:2px solid var(--ink);background:var(--ink);color:var(--paper);font-family:'Noto Serif SC',serif;font-size:.85rem;font-weight:700;cursor:pointer;transition:background .2s,color .2s;border-radius:2px;}
  .btn-match:hover{background:var(--accent2);border-color:var(--accent2);}
  .btn-chat{padding:9px 13px;border:2px solid var(--ink);background:var(--paper);color:var(--ink);font-size:.85rem;cursor:pointer;transition:background .2s;border-radius:2px;}
  .btn-chat:hover{background:var(--warm);}
  .btn-detail{padding:9px 13px;border:2px solid var(--border);background:var(--paper);color:var(--muted);font-size:.78rem;cursor:pointer;transition:all .2s;border-radius:2px;font-family:'Space Mono',monospace;}
  .btn-detail:hover{border-color:var(--ink);color:var(--ink);}

  .empty-state{padding:60px;text-align:center;color:var(--muted);grid-column:1/-1;border-right:2px solid var(--ink);border-bottom:2px solid var(--ink);}
  .empty-state a{color:var(--accent);text-decoration:none;font-weight:700;}

  .toast{position:fixed;bottom:24px;left:50%;transform:translateX(-50%);background:var(--ink);color:var(--paper);padding:10px 22px;font-size:.85rem;font-family:'Space Mono',monospace;z-index:999;opacity:0;transition:opacity .3s;pointer-events:none;border-radius:2px;}
  .toast.show{opacity:1;}
</style>
</head>
<body>
<nav>
  <a href="index.jsp" class="logo">Study<span>Buddy</span></a>
  <ul>
    <li><a href="index.jsp">首页</a></li>
    <li><a href="demands.jsp">需求广场</a></li>
    <li><a href="group.jsp">学习小组</a></li>
    <li><a href="match.jsp" class="active">智能匹配</a></li>
    <li><a href="chat.jsp">聊天</a></li>
    <li><a href="profile.jsp">我的</a></li>
    <li><span class="user-badge"><%= h(me.getName()) %></span></li>
    <li><a href="user?action=logout" class="nav-cta" onclick="doLogout(event)">退出</a></li>
  </ul>
</nav>

<div class="page">
  <div class="page-header">
    <div>
      <h2>智能匹配推荐</h2>
      <div class="sub">SIX-DIMENSIONAL AI MATCH · TOP 10</div>
    </div>
    <a href="publish.jsp" style="font-family:'Space Mono',monospace;font-size:.78rem;color:var(--muted);text-decoration:none;">没有结果？先<span style="color:var(--accent);font-weight:700;">发布需求 →</span></a>
  </div>

  <div class="algo-strip">
    <div class="algo-item"><div class="algo-num">25%</div><div class="algo-label">学科匹配</div></div>
    <div class="algo-item"><div class="algo-num">25%</div><div class="algo-label">时间契合</div></div>
    <div class="algo-item"><div class="algo-num">15%</div><div class="algo-label">位置偏好</div></div>
    <div class="algo-item"><div class="algo-num">15%</div><div class="algo-label">信誉评分</div></div>
    <div class="algo-item"><div class="algo-num">10%</div><div class="algo-label">学习方式</div></div>
    <div class="algo-item"><div class="algo-num">10%</div><div class="algo-label">分类加分</div></div>
  </div>

  <div class="match-grid" id="matchGrid">
    <div class="empty-state">⏳ 正在计算匹配度…</div>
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

<script>
  function doLogout(e) {
    e.preventDefault();
    fetch('user', {method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'action=logout'})
      .finally(function() {
        var m = document.getElementById('logoutModal');
        m.style.display = 'flex';
        setTimeout(function() { window.location.href = 'index.jsp'; }, 1500);
      });
  }

  var colors=['#c84b2a','#2a7a5c','#d4a94a','#5c4a8a','#2a5c7a','#7a2a5c','#4a7a2a','#7a5c2a'];
  function colorFor(n){return colors[(n||'?').charCodeAt(0)%colors.length];}
  function showToast(m){var t=document.getElementById('toast');t.textContent=m;t.classList.add('show');setTimeout(function(){t.classList.remove('show');},2500);}
  function esc(s){if(!s)return'';var d=document.createElement('div');d.appendChild(document.createTextNode(s));return d.innerHTML;}

  function scoreClass(s){return s>=80?'high':s>=60?'mid':'low';}

  fetch('match',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=recommend'})
  .then(function(r){return r.json();})
  .then(function(data){
    var g=document.getElementById('matchGrid');
    if(data.code!==200||!data.data||!data.data.length){
      g.innerHTML='<div class="empty-state">暂无推荐结果，请先<a href="publish.jsp">发布学习需求</a>，系统才能为你匹配</div>';return;
    }
    var html='';
    data.data.forEach(function(m,i){
      var u=m.user,name=u.name||'同学',col=colorFor(name),score=m.score||0;
      var tags=(u.subjectTags||'').split(',').filter(Boolean);
      var cls=scoreClass(score);

      html+='<div class="match-card">';
      html+='<div class="mc-top"><div class="mc-avatar" style="background:'+col+'">'+esc(name).charAt(0)+'</div>';
      html+='<div class="mc-info"><strong>'+esc(name)+'</strong><span>'+esc(u.department||'')+(u.grade?' · '+esc(u.grade):'')+'</span></div>';
      html+='<div class="mc-score-badge '+cls+'">'+score.toFixed(1)+'%</div></div>';
      if(tags.length){html+='<div class="mc-tags">';tags.slice(0,5).forEach(function(t){html+='<span class="mc-tag">'+esc(t)+'</span>';});html+='</div>';}
      if(u.studyPreference)html+='<div class="mc-pref">'+esc(u.studyPreference)+'</div>';
      html+='<div class="bar-wrap"><div class="bar-label"><span>综合匹配度</span><span>'+score.toFixed(1)+'%</span></div>';
      html+='<div class="bar-track"><div class="bar-fill '+cls+'" style="width:'+Math.min(score,100)+'%"></div></div></div>';

      // 各维度分数明细
      html+='<div class="score-details" id="detail_'+i+'">';
      var dims=[{l:'学科',v:m.subjectScore||0},{l:'时间',v:m.timeScore||0},{l:'位置',v:m.locationScore||0},{l:'信誉',v:m.reputationScore||0},{l:'方式',v:m.methodScore||0},{l:'分类',v:m.categoryScore||0}];
      dims.forEach(function(d){
        var dc=scoreClass(d.v);
        html+='<div class="score-row"><span class="score-label">'+d.l+'</span><div class="score-bar-track"><div class="score-bar-fill" style="width:'+Math.min(d.v,100)+'%;background:'+(dc==='high'?'var(--accent2)':dc==='mid'?'var(--gold)':'var(--accent)')+'"></div></div><span class="score-val">'+d.v.toFixed(0)+'%</span></div>';
      });
      html+='</div>';

      html+='<div class="mc-actions"><button class="btn-match" onclick="sendReq('+u.userId+')">发起匹配</button>';
      html+='<button class="btn-detail" onclick="toggleDetail('+i+')">详情</button>';
      html+='<button class="btn-chat" onclick="location.href=\'chat.jsp?receiverId='+u.userId+'\'">💬</button></div>';
      html+='</div>';
    });
    g.innerHTML=html;
  })
  .catch(function(){document.getElementById('matchGrid').innerHTML='<div class="empty-state">加载失败，请刷新重试</div>';});

  function toggleDetail(idx){
    var el=document.getElementById('detail_'+idx);
    if(el)el.classList.toggle('show');
  }

  function sendReq(uid){
    fetch('match',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=sendRequest&receiverId='+uid+'&message=我想和你成为学习搭子！'})
    .then(function(r){return r.json();}).then(function(d){showToast(d.message||'请求已发送');}).catch(function(){showToast('发送失败');});
  }
</script>
</body>
</html>
