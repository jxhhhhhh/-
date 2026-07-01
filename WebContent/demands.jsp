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
<title>需求广场 · StudyBuddy</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Noto+Serif+SC:wght@400;600;700&family=Space+Mono:wght@400;700&display=swap" rel="stylesheet">
<style>
  :root{--ink:#1a1008;--paper:#f5f0e8;--warm:#e8dcc8;--accent:#c84b2a;--accent2:#2a7a5c;--gold:#d4a94a;--muted:#8a7a6a;--card:#faf7f2;--border:#d8cfc0;}
  *{margin:0;padding:0;box-sizing:border-box;}
  body{font-family:'Noto Serif SC',serif;background:var(--paper);color:var(--ink);min-height:100vh;}

  /* NAV — identical to index */
  nav{display:flex;align-items:center;justify-content:space-between;padding:18px 48px;border-bottom:2px solid var(--ink);background:var(--paper);position:sticky;top:0;z-index:100;}
  .logo{font-family:'Space Mono',monospace;font-size:1.1rem;font-weight:700;letter-spacing:.05em;color:var(--ink);text-decoration:none;}
  .logo span{color:var(--accent);}
  nav ul{display:flex;gap:28px;list-style:none;align-items:center;}
  nav ul a{text-decoration:none;color:var(--ink);font-size:.88rem;letter-spacing:.04em;transition:color .2s;position:relative;}
  nav ul a::after{content:'';position:absolute;bottom:-3px;left:0;width:0;height:2px;background:var(--accent);transition:width .25s;}
  nav ul a:hover{color:var(--accent);}
  nav ul a:hover::after{width:100%;}
  nav ul a.active{color:var(--accent);}
  nav ul a.active::after{width:100%;}
  .nav-cta{background:var(--ink);color:var(--paper)!important;padding:7px 18px;border-radius:2px;font-size:.82rem!important;transition:background .2s!important;}
  .nav-cta:hover{background:var(--accent)!important;}
  .nav-cta::after{display:none!important;}
  .user-badge{font-family:'Space Mono',monospace;font-size:.75rem;color:var(--muted);letter-spacing:.04em;}

  /* PAGE */
  .page{max-width:1200px;margin:0 auto;padding:40px 48px;}

  /* TOOLBAR */
  .toolbar{display:flex;align-items:baseline;justify-content:space-between;margin-bottom:32px;border-bottom:2px solid var(--ink);padding-bottom:20px;}
  .toolbar h2{font-size:2rem;font-weight:700;letter-spacing:-.02em;}
  .toolbar .sub{font-family:'Space Mono',monospace;font-size:.72rem;color:var(--muted);letter-spacing:.08em;}
  .btn-publish{
    background:var(--accent);color:var(--paper);border:2px solid var(--accent);
    padding:10px 22px;font-family:'Noto Serif SC',serif;font-size:.88rem;font-weight:700;
    cursor:pointer;text-decoration:none;display:inline-block;border-radius:2px;
    transition:background .2s,color .2s;letter-spacing:.04em;
  }
  .btn-publish:hover{background:transparent;color:var(--accent);}

  /* CATEGORY TABS */
  .cat-row{display:flex;gap:10px;flex-wrap:wrap;margin-bottom:24px;}
  .cat-tab{
    font-family:'Space Mono',monospace;font-size:.72rem;letter-spacing:.08em;
    padding:6px 16px;border:1.5px solid var(--ink);background:var(--paper);
    cursor:pointer;transition:all .15s;border-radius:2px;color:var(--ink);
  }
  .cat-tab:hover{background:var(--warm);}
  .cat-tab.active{background:var(--ink);color:var(--paper);}

  /* SEARCH */
  .search-row{margin-bottom:32px;}
  .search-row input{
    width:100%;padding:12px 16px;border:2px solid var(--ink);background:var(--paper);
    font-family:'Noto Serif SC',serif;font-size:.95rem;color:var(--ink);
    outline:none;transition:box-shadow .2s;border-radius:2px;
  }
  .search-row input:focus{box-shadow:4px 4px 0 var(--ink);}

  /* CARDS */
  .cards-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(340px,1fr));gap:0;border-top:2px solid var(--ink);border-left:2px solid var(--ink);}
  .demand-card{
    background:var(--card);border-right:2px solid var(--ink);border-bottom:2px solid var(--ink);
    padding:28px 30px;transition:background .2s;
  }
  .demand-card:hover{background:var(--warm);}
  .card-top{display:flex;align-items:center;gap:14px;margin-bottom:16px;}
  .c-avatar{width:44px;height:44px;border-radius:50%;border:2px solid var(--ink);display:flex;align-items:center;justify-content:center;font-weight:700;color:var(--paper);font-size:1rem;flex-shrink:0;}
  .c-meta strong{display:block;font-size:.95rem;font-weight:700;margin-bottom:2px;}
  .c-meta span{font-size:.75rem;color:var(--muted);font-family:'Space Mono',monospace;}
  .card-tags{display:flex;gap:6px;flex-wrap:wrap;margin-bottom:12px;}
  .tag-cat{font-family:'Space Mono',monospace;font-size:.68rem;padding:3px 10px;border:1.5px solid var(--accent);color:var(--accent);border-radius:2px;}
  .tag-sub{font-family:'Space Mono',monospace;font-size:.68rem;padding:3px 10px;border:1.5px solid var(--accent2);color:var(--accent2);border-radius:2px;}
  .card-goal{font-size:.88rem;line-height:1.7;margin-bottom:14px;color:var(--ink);}
  .card-info{display:flex;gap:16px;font-size:.72rem;color:var(--muted);font-family:'Space Mono',monospace;margin-bottom:18px;flex-wrap:wrap;}
  .card-actions{display:flex;gap:8px;}
  .btn-match{
    flex:1;padding:9px;border:2px solid var(--ink);background:var(--ink);color:var(--paper);
    font-family:'Noto Serif SC',serif;font-size:.85rem;font-weight:700;cursor:pointer;
    transition:background .2s,color .2s;border-radius:2px;
  }
  .btn-match:hover{background:var(--accent2);border-color:var(--accent2);}
  .btn-chat{padding:9px 13px;border:2px solid var(--ink);background:var(--paper);color:var(--ink);font-size:.85rem;cursor:pointer;transition:background .2s;border-radius:2px;}
  .btn-chat:hover{background:var(--warm);}

  .empty-state{padding:60px;text-align:center;color:var(--muted);grid-column:1/-1;border-right:2px solid var(--ink);border-bottom:2px solid var(--ink);}
  .empty-state a{color:var(--accent);text-decoration:none;font-weight:700;}

  /* toast */
  .toast{position:fixed;bottom:24px;left:50%;transform:translateX(-50%);background:var(--ink);color:var(--paper);padding:10px 22px;font-size:.85rem;font-family:'Space Mono',monospace;z-index:999;opacity:0;transition:opacity .3s;pointer-events:none;border-radius:2px;}
  .toast.show{opacity:1;}

  /* EDIT MODAL */
  .edit-overlay{display:none;position:fixed;inset:0;background:rgba(26,16,8,.55);z-index:2000;align-items:center;justify-content:center;}
  .edit-modal{background:var(--paper);border:2px solid var(--ink);box-shadow:8px 8px 0 var(--ink);padding:36px 40px;width:520px;max-height:80vh;overflow-y:auto;}
  .edit-modal h3{font-size:1.3rem;font-weight:700;margin-bottom:4px;}
  .edit-modal .sub{font-family:'Space Mono',monospace;font-size:.68rem;color:var(--muted);letter-spacing:.08em;margin-bottom:20px;}
  .edit-modal .form-group{margin-bottom:14px;}
  .edit-modal .form-group label{display:block;font-size:.8rem;font-weight:700;letter-spacing:.04em;margin-bottom:6px;}
  .edit-modal .form-group input,.edit-modal .form-group textarea,.edit-modal .form-group select{
    width:100%;padding:9px 12px;border:2px solid var(--ink);background:var(--card);
    font-family:'Noto Serif SC',serif;font-size:.88rem;color:var(--ink);outline:none;border-radius:2px;
  }
  .edit-modal .form-group textarea{resize:vertical;min-height:60px;}
  .edit-chip-group{display:flex;flex-wrap:wrap;gap:6px;}
  .edit-chip{font-family:'Space Mono',monospace;font-size:.7rem;padding:5px 12px;border:1.5px solid var(--ink);background:var(--paper);cursor:pointer;transition:all .15s;border-radius:2px;user-select:none;}
  .edit-chip:hover{background:var(--warm);}
  .edit-chip.active{background:var(--ink);color:var(--paper);}
  .edit-actions{display:flex;gap:10px;margin-top:20px;}
  .edit-actions button{flex:1;padding:10px;font-family:'Noto Serif SC',serif;font-size:.88rem;font-weight:700;cursor:pointer;border:2px solid var(--ink);border-radius:2px;transition:all .15s;}
  .btn-edit-save{background:var(--ink);color:var(--paper);}
  .btn-edit-save:hover{background:var(--accent2);border-color:var(--accent2);}
  .btn-edit-cancel{background:var(--paper);color:var(--ink);}
  .btn-edit-cancel:hover{background:var(--warm);}
</style>
</head>
<body>
<nav>
  <a href="index.jsp" class="logo">Study<span>Buddy</span></a>
  <ul>
    <li><a href="index.jsp">首页</a></li>
    <li><a href="demands.jsp" class="active">需求广场</a></li>
    <li><a href="group.jsp">学习小组</a></li>
    <li><a href="match.jsp">智能匹配</a></li>
    <li><a href="chat.jsp">聊天</a></li>
    <li><a href="profile.jsp">我的</a></li>
    <li><span class="user-badge"><%= h(me.getName()) %></span></li>
    <li><a href="user?action=logout" class="nav-cta" onclick="doLogout(event)">退出</a></li>
  </ul>
</nav>

<div class="page">
  <div class="toolbar">
    <div>
      <h2>需求广场</h2>
      <div class="sub">STUDY DEMAND BOARD</div>
    </div>
    <a href="publish.jsp" class="btn-publish">＋ 发布需求</a>
  </div>

  <div class="cat-row" id="catRow">
    <span class="cat-tab active" data-cat="">ALL</span>
    <span class="cat-tab" data-cat="学习">📚 学习</span>
    <span class="cat-tab" data-cat="竞赛">🏆 竞赛</span>
    <span class="cat-tab" data-cat="考研">📖 考研</span>
    <span class="cat-tab" data-cat="运动">⚽ 运动</span>
    <span class="cat-tab" data-cat="留学">🌍 留学</span>
    <span class="cat-tab" data-cat="兴趣">🎨 兴趣</span>
    <span class="cat-tab" data-cat="求职">💼 求职</span>
    <span class="cat-tab" data-cat="其他">📌 其他</span>
  </div>

  <div class="search-row">
    <input type="text" id="searchInput" placeholder="搜索学科、目标关键词…">
  </div>

  <div class="cards-grid" id="cardsGrid">
    <div class="empty-state">⏳ 加载中…</div>
  </div>
</div>

<div id="logoutModal" style="display:none;position:fixed;inset:0;background:rgba(26,16,8,.55);z-index:2000;align-items:center;justify-content:center;">
  <div style="background:var(--paper);border:2px solid var(--ink);box-shadow:8px 8px 0 var(--ink);padding:40px 48px;text-align:center;min-width:280px;">
    <div style="font-family:'Space Mono',monospace;font-size:.72rem;letter-spacing:.12em;color:var(--muted);margin-bottom:10px;">GOODBYE</div>
    <div style="font-size:1.15rem;font-weight:700;margin-bottom:6px;">已退出登录</div>
    <div style="font-size:.85rem;color:var(--muted);">正在返回首页…</div>
  </div>
</div>

<!-- EDIT MODAL -->
<div class="edit-overlay" id="editOverlay">
  <div class="edit-modal">
    <h3>编辑需求</h3>
    <div class="sub">EDIT DEMAND</div>
    <input type="hidden" id="editDemandId">
    <div class="form-group">
      <label>分类 <span style="color:var(--accent)">*</span></label>
      <div class="edit-chip-group" id="editCatChips">
        <span class="edit-chip" data-v="学习">📚 学习</span>
        <span class="edit-chip" data-v="竞赛">🏆 竞赛</span>
        <span class="edit-chip" data-v="考研">📖 考研</span>
        <span class="edit-chip" data-v="运动">⚽ 运动</span>
        <span class="edit-chip" data-v="留学">🌍 留学</span>
        <span class="edit-chip" data-v="兴趣">🎨 兴趣</span>
        <span class="edit-chip" data-v="求职">💼 求职</span>
        <span class="edit-chip" data-v="其他">📌 其他</span>
      </div>
    </div>
    <div class="form-group">
      <label>学科标签 <span style="color:var(--accent)">*</span></label>
      <input type="text" id="editSubjectTag" placeholder="如：Java, 数据结构">
    </div>
    <div class="form-group">
      <label>学习目标 <span style="color:var(--accent)">*</span></label>
      <textarea id="editGoal" placeholder="描述你的学习目标…"></textarea>
    </div>
    <div class="form-group">
      <label>时间安排</label>
      <input type="text" id="editSchedule" placeholder="如：周一至周五晚上7-9点">
    </div>
    <div class="form-group">
      <label>位置偏好</label>
      <input type="text" id="editLocationPref" placeholder="如：图书馆">
    </div>
    <div class="form-group">
      <label>学习方式</label>
      <select id="editStudyMethod">
        <option value="">请选择</option>
        <option value="讨论">讨论型 — 喜欢互相讨论</option>
        <option value="安静">安静型 — 各自专注</option>
        <option value="混合">混合型 — 先讨论后独立</option>
      </select>
    </div>
    <div class="edit-actions">
      <button class="btn-edit-cancel" onclick="closeEditModal()">取消</button>
      <button class="btn-edit-save" onclick="submitEdit()">保存修改</button>
    </div>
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

  var allDemands=[],currentCat='';
  var MY_ID=<%= me.getUserId() %>;
  var colors=['#c84b2a','#2a7a5c','#d4a94a','#5c4a8a','#2a5c7a','#7a2a5c','#4a7a2a','#7a5c2a'];
  function colorFor(n){return colors[(n||'?').charCodeAt(0)%colors.length];}
  function showToast(m){var t=document.getElementById('toast');t.textContent=m;t.classList.add('show');setTimeout(function(){t.classList.remove('show');},2500);}
  function esc(s){if(!s)return'';var d=document.createElement('div');d.appendChild(document.createTextNode(s));return d.innerHTML;}

  function loadDemands(){
    var body='action=list'+(currentCat?'&category='+encodeURIComponent(currentCat):'');
    fetch('demand',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:body})
    .then(function(r){return r.json();})
    .then(function(d){allDemands=d.code===200?(d.data||[]):[];renderCards(allDemands);})
    .catch(function(){document.getElementById('cardsGrid').innerHTML='<div class="empty-state">加载失败，请刷新重试</div>';});
  }

  function renderCards(list){
    var kw=document.getElementById('searchInput').value.trim().toLowerCase();
    var f=list.filter(function(d){
      return !kw||(d.goal||'').toLowerCase().includes(kw)||(d.subjectTag||'').toLowerCase().includes(kw)||(d.category||'').toLowerCase().includes(kw);
    });
    var g=document.getElementById('cardsGrid');
    if(!f.length){g.innerHTML='<div class="empty-state">暂无需求，<a href="publish.jsp">发布一个</a>吧</div>';return;}
    var html='';
    f.forEach(function(d){
      var uname=d.user?d.user.name:'同学';
      var udept=d.user?(d.user.department||''):'';
      var ugrade=d.user?(d.user.grade||''):'';
      var col=colorFor(uname);
      var isMe=(d.userId===MY_ID);
      html+='<div class="demand-card">';
      html+='<div class="card-top"><div class="c-avatar" style="background:'+col+'">'+esc(uname).charAt(0)+'</div>';
      html+='<div class="c-meta"><strong>'+esc(uname)+(isMe?' <span style="font-size:.65rem;background:var(--accent);color:var(--paper);padding:1px 6px;border-radius:2px;vertical-align:middle;">我</span>':'')+'</strong>';
      html+='<span>'+esc(udept)+(ugrade?' · '+esc(ugrade):'')+'</span></div></div>';
      html+='<div class="card-tags">';
      if(d.category)html+='<span class="tag-cat">'+esc(d.category)+'</span>';
      if(d.subjectTag)html+='<span class="tag-sub">'+esc(d.subjectTag)+'</span>';
      html+='</div>';
      html+='<div class="card-goal">'+esc(d.goal)+'</div>';
      html+='<div class="card-info">';
      if(d.schedule)html+='<span>🕐 '+esc(d.schedule)+'</span>';
      if(d.locationPref)html+='<span>📍 '+esc(d.locationPref)+'</span>';
      if(d.studyMethod)html+='<span>💬 '+esc(d.studyMethod)+'</span>';
      html+='</div>';
      html+='<div class="card-actions">';
      if(isMe){
        html+='<button class="btn-match" style="background:var(--muted);border-color:var(--muted);cursor:default;" disabled>我的需求</button>';
        html+='<button class="btn-chat" onclick="editDemand('+d.demandId+')" title="编辑" style="color:var(--accent2);border-color:var(--accent2);">✏️</button>';
        html+='<button class="btn-chat" onclick="deleteDemand('+d.demandId+')" title="删除" style="color:var(--accent);border-color:var(--accent);">🗑</button>';
      } else if(sentRequests[d.userId]){
        html+='<button class="btn-match" style="background:var(--gold);border-color:var(--gold);cursor:default;" disabled>请求已发送</button>';
        html+='<button class="btn-chat" onclick="location.href=\'chat.jsp?receiverId='+d.userId+'\'">💬</button>';
      } else {
        html+='<button class="btn-match" onclick="sendReq('+d.userId+','+d.demandId+')">发起匹配</button>';
        html+='<button class="btn-chat" onclick="location.href=\'chat.jsp?receiverId='+d.userId+'\'">💬</button>';
      }
      html+='</div></div>';
    });
    g.innerHTML=html;
  }

  var sentRequests={}; // 记录已发送的请求

  // 加载已发送请求
  function loadSentRequests(){
    fetch('match',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=myRequests'})
    .then(function(r){return r.json();}).then(function(d){
      if(d.code===200&&d.data&&d.data.sent){
        d.data.sent.forEach(function(r){if(r.status==='pending'||r.status==='accepted')sentRequests[r.receiverId]=true;});
        renderCards(allDemands);
      }
    }).catch(function(){});
  }

  function sendReq(uid,did){
    var msg=prompt('发送附言（可选）：','我想和你成为学习搭子！');
    if(msg===null)return;
    fetch('match',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},
      body:'action=sendRequest&receiverId='+uid+'&demandId='+did+'&message='+encodeURIComponent(msg||'我想和你成为学习搭子！')})
    .then(function(r){return r.json();}).then(function(d){
      showToast(d.message||'请求已发送');
      if(d.code===200){sentRequests[uid]=true;renderCards(allDemands);}
    }).catch(function(){showToast('发送失败');});
  }

  function deleteDemand(did){
    if(!confirm('确定删除这条需求吗？'))return;
    fetch('demand',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},
      body:'action=delete&demandId='+did})
    .then(function(r){return r.json();}).then(function(d){
      showToast(d.message||'已删除');
      if(d.code===200)loadDemands();
    }).catch(function(){showToast('删除失败');});
  }

  // ——— EDIT MODAL ———
  function editDemand(did){
    var d=allDemands.find(function(x){return x.demandId===did;});
    if(!d)return;
    document.getElementById('editDemandId').value=did;
    document.getElementById('editSubjectTag').value=d.subjectTag||'';
    document.getElementById('editGoal').value=d.goal||'';
    document.getElementById('editSchedule').value=d.schedule||'';
    document.getElementById('editLocationPref').value=d.locationPref||'';
    document.getElementById('editStudyMethod').value=d.studyMethod||'';
    // category chips
    document.querySelectorAll('#editCatChips .edit-chip').forEach(function(c){
      c.classList.toggle('active',c.dataset.v===d.category);
    });
    document.getElementById('editOverlay').style.display='flex';
  }

  function closeEditModal(){
    document.getElementById('editOverlay').style.display='none';
  }

  document.getElementById('editCatChips').addEventListener('click',function(e){
    var c=e.target.closest('.edit-chip');if(!c)return;
    document.querySelectorAll('#editCatChips .edit-chip').forEach(function(x){x.classList.remove('active');});
    c.classList.add('active');
  });

  function submitEdit(){
    var did=document.getElementById('editDemandId').value;
    var catEl=document.querySelector('#editCatChips .edit-chip.active');
    var category=catEl?catEl.dataset.v:'';
    var subjectTag=document.getElementById('editSubjectTag').value.trim();
    var goal=document.getElementById('editGoal').value.trim();
    var schedule=document.getElementById('editSchedule').value.trim();
    var locationPref=document.getElementById('editLocationPref').value.trim();
    var studyMethod=document.getElementById('editStudyMethod').value;
    if(!category||!subjectTag||!goal){showToast('请填写分类、学科标签和目标');return;}
    var body='action=update&demandId='+did+'&category='+encodeURIComponent(category)
      +'&subjectTag='+encodeURIComponent(subjectTag)+'&goal='+encodeURIComponent(goal)
      +'&schedule='+encodeURIComponent(schedule)+'&locationPref='+encodeURIComponent(locationPref)
      +'&studyMethod='+encodeURIComponent(studyMethod);
    fetch('demand',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:body})
    .then(function(r){return r.json();}).then(function(d){
      showToast(d.message||'更新成功');
      if(d.code===200){closeEditModal();loadDemands();}
    }).catch(function(){showToast('更新失败');});
  }

  document.getElementById('catRow').addEventListener('click',function(e){
    var t=e.target.closest('.cat-tab');if(!t)return;
    document.querySelectorAll('.cat-tab').forEach(function(x){x.classList.remove('active');});
    t.classList.add('active');currentCat=t.dataset.cat;loadDemands();
  });
  document.getElementById('searchInput').addEventListener('input',function(){renderCards(allDemands);});
  loadDemands();
  loadSentRequests();
</script>
</body>
</html>
