<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.campus.studybuddy.model.User" %>
<%! String h(String s){if(s==null)return"";return s.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;").replace("\"","&quot;").replace("'","&#39;");} %>
<%
    User me = (User) session.getAttribute("user");
    if (me == null) { response.sendRedirect("login.jsp"); return; }
    String receiverIdParam = request.getParameter("receiverId");
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>聊天 · StudyBuddy</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Noto+Serif+SC:wght@400;600;700&family=Space+Mono:wght@400;700&display=swap" rel="stylesheet">
<style>
  :root{--ink:#1a1008;--paper:#f5f0e8;--warm:#e8dcc8;--accent:#c84b2a;--accent2:#2a7a5c;--gold:#d4a94a;--muted:#8a7a6a;--card:#faf7f2;--border:#d8cfc0;}
  *{margin:0;padding:0;box-sizing:border-box;}
  html,body{height:100%;}
  body{font-family:'Noto Serif SC',serif;background:var(--paper);color:var(--ink);display:flex;flex-direction:column;}

  nav{display:flex;align-items:center;justify-content:space-between;padding:18px 48px;border-bottom:2px solid var(--ink);background:var(--paper);flex-shrink:0;}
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

  /* LAYOUT */
  .chat-wrap{display:flex;flex:1;overflow:hidden;border-top:0;}

  /* SIDEBAR */
  .sidebar{width:280px;background:var(--card);border-right:2px solid var(--ink);display:flex;flex-direction:column;flex-shrink:0;}
  .sidebar-head{padding:16px 20px;border-bottom:2px solid var(--ink);font-family:'Space Mono',monospace;font-size:.72rem;letter-spacing:.1em;text-transform:uppercase;color:var(--muted);}
  .partner-list{flex:1;overflow-y:auto;}
  .partner-item{padding:14px 20px;border-bottom:1px solid var(--border);cursor:pointer;transition:background .15s;display:flex;align-items:center;gap:12px;}
  .partner-item:hover{background:var(--warm);}
  .partner-item.active{background:var(--warm);border-left:3px solid var(--accent);}
  .p-avatar-wrap{position:relative;flex-shrink:0;}
  .p-avatar{width:38px;height:38px;border-radius:50%;border:2px solid var(--ink);display:flex;align-items:center;justify-content:center;font-weight:700;color:var(--paper);font-size:.85rem;}
  .p-badge{position:absolute;top:-4px;right:-4px;min-width:18px;height:18px;border-radius:9px;background:var(--accent);color:var(--paper);font-family:'Space Mono',monospace;font-size:.6rem;font-weight:700;display:flex;align-items:center;justify-content:center;padding:0 4px;border:2px solid var(--card);}
  .p-info{flex:1;min-width:0;}
  .p-info strong{display:block;font-size:.88rem;font-weight:700;margin-bottom:2px;}
  .p-preview{font-size:.72rem;color:var(--muted);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;max-width:150px;}
  .p-time{font-size:.62rem;color:var(--muted);font-family:'Space Mono',monospace;flex-shrink:0;align-self:flex-start;margin-top:2px;}
  .sidebar-empty{padding:32px 20px;text-align:center;color:var(--muted);font-size:.85rem;}
  .sidebar-empty a{color:var(--accent);text-decoration:none;font-weight:700;}

  /* CHAT AREA */
  .chat-area{flex:1;display:flex;flex-direction:column;overflow:hidden;background:var(--paper);}
  .chat-header{padding:16px 24px;background:var(--card);border-bottom:2px solid var(--ink);display:flex;align-items:center;gap:14px;flex-shrink:0;}
  .ch-avatar{width:40px;height:40px;border-radius:50%;border:2px solid var(--ink);display:flex;align-items:center;justify-content:center;font-weight:700;color:var(--paper);font-size:.9rem;}
  .ch-name{font-size:.95rem;font-weight:700;}
  .ch-sub{font-size:.72rem;color:var(--muted);font-family:'Space Mono',monospace;}

  .messages{flex:1;overflow-y:auto;padding:24px;display:flex;flex-direction:column;gap:14px;}
  .msg{display:flex;align-items:flex-end;gap:10px;max-width:68%;}
  .msg.sent{align-self:flex-end;flex-direction:row-reverse;}
  .msg.recv{align-self:flex-start;}
  .msg-avatar{width:30px;height:30px;border-radius:50%;border:1.5px solid var(--ink);display:flex;align-items:center;justify-content:center;font-weight:700;color:var(--paper);font-size:.72rem;flex-shrink:0;}
  .bubble{padding:10px 15px;font-size:.9rem;line-height:1.6;word-break:break-word;}
  .msg.sent .bubble{background:var(--ink);color:var(--paper);}
  .msg.recv .bubble{background:var(--card);color:var(--ink);border:1.5px solid var(--border);}
  .msg-time{font-size:.65rem;color:var(--muted);font-family:'Space Mono',monospace;margin-top:4px;}
  .msg.sent .msg-time{text-align:right;}

  .chat-empty{flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;color:var(--muted);}
  .chat-empty .icon{font-size:2.5rem;margin-bottom:10px;}
  .no-chat{flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;color:var(--muted);}
  .no-chat .icon{font-size:3rem;margin-bottom:14px;}
  .no-chat p{font-size:.95rem;margin-bottom:8px;}
  .no-chat a{color:var(--accent);text-decoration:none;font-weight:700;}

  /* INPUT */
  .chat-input-area{padding:16px 20px;background:var(--card);border-top:2px solid var(--ink);display:flex;gap:10px;align-items:flex-end;flex-shrink:0;}
  .chat-input-area textarea{
    flex:1;padding:10px 14px;border:2px solid var(--ink);background:var(--paper);
    font-family:'Noto Serif SC',serif;font-size:.9rem;color:var(--ink);
    resize:none;outline:none;max-height:100px;line-height:1.5;
    transition:box-shadow .2s;
  }
  .chat-input-area textarea:focus{box-shadow:3px 3px 0 var(--ink);}
  .btn-send{
    padding:10px 22px;border:2px solid var(--ink);background:var(--ink);color:var(--paper);
    font-family:'Noto Serif SC',serif;font-size:.9rem;font-weight:700;cursor:pointer;
    transition:background .2s,color .2s;white-space:nowrap;
  }
  .btn-send:hover{background:var(--accent);border-color:var(--accent);}
  .btn-send:disabled{opacity:.5;pointer-events:none;}

  ::-webkit-scrollbar{width:4px;}
  ::-webkit-scrollbar-track{background:var(--warm);}
  ::-webkit-scrollbar-thumb{background:var(--border);}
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
    <li><a href="chat.jsp" class="active">聊天</a></li>
    <li><a href="profile.jsp">我的</a></li>
    <li><span class="user-badge"><%= h(me.getName()) %></span></li>
    <li><a href="user?action=logout" class="nav-cta" onclick="doLogout(event)">退出</a></li>
  </ul>
</nav>

<div class="chat-wrap">
  <div class="sidebar">
    <div class="sidebar-head">Messages</div>
    <div class="partner-list" id="partnerList">
      <div class="sidebar-empty">暂无聊天记录<br><a href="demands.jsp">去找搭子</a></div>
    </div>
  </div>
  <div class="chat-area" id="chatArea">
    <div class="no-chat" id="noChatTip">
      <div class="icon">✉️</div>
      <p>选择一个搭子开始聊天</p>
      <a href="match.jsp">去智能匹配 →</a>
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

  var ME_ID=<%= me.getUserId() %>,ME_NAME=<%= "\"" + h(me.getName()).replace("\"", "\\\"") + "\"" %>;
  var colors=['#c84b2a','#2a7a5c','#d4a94a','#5c4a8a','#2a5c7a','#7a2a5c','#4a7a2a','#7a5c2a'];
  function colorFor(n){return colors[(n||'?').charCodeAt(0)%colors.length];}
  var currentReceiverId=null,currentReceiverName='',pollTimer=null;
  var initId='<%= receiverIdParam != null ? receiverIdParam : "" %>';

  // 侧边栏数据缓存
  var partnersCache=[];

  // 加载侧边栏搭子列表（含未读数和最后消息预览）
  function loadSidebar(openId){
    fetch('chat',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=myPartners'})
    .then(function(r){return r.json();})
    .then(function(data){
      var partners=(data.code===200&&data.data)?data.data:[];
      partnersCache=partners;
      var contacts=partners.map(function(u){
        return {
          id:u.userId,
          name:u.name||('搭子 #'+u.userId),
          unread:u.unreadCount||0,
          lastMsg:u.lastMessage||'',
          lastTime:u.lastTime||''
        };
      });
      // 如果 URL 带 receiverId 但不在列表中，也加进去
      if(openId){
        var oid=parseInt(openId);
        var found=contacts.some(function(c){return c.id===oid;});
        if(!found)contacts.unshift({id:oid,name:'搭子 #'+oid,unread:0,lastMsg:'',lastTime:''});
      }
      renderSidebar(contacts,openId?parseInt(openId):(contacts[0]?contacts[0].id:null));
    })
    .catch(function(){if(openId)renderSidebar([{id:parseInt(openId),name:'搭子 #'+oid,unread:0,lastMsg:'',lastTime:''}],parseInt(openId));});
  }

  function renderSidebar(contacts,openId){
    var list=document.getElementById('partnerList');
    if(!contacts.length){list.innerHTML='<div class="sidebar-empty">暂无搭子<br><a href="match.jsp">去智能匹配</a></div>';return;}
    var html='';
    contacts.forEach(function(c){
      var col=colorFor(c.name);
      html+='<div class="partner-item" id="pi_'+c.id+'" onclick="openChat('+c.id+',this.dataset.name)" data-name="'+esc(c.name)+'">';
      html+='<div class="p-avatar-wrap"><div class="p-avatar" style="background:'+col+'">'+esc(c.name).charAt(0)+'</div>';
      if(c.unread>0)html+='<div class="p-badge">'+(c.unread>99?'99+':c.unread)+'</div>';
      html+='</div>';
      html+='<div class="p-info"><strong>'+esc(c.name)+'</strong>';
      if(c.lastMsg)html+='<div class="p-preview">'+esc(c.lastMsg)+'</div>';
      else html+='<div class="p-preview" style="color:var(--border);">暂无消息</div>';
      html+='</div>';
      if(c.lastTime)html+='<div class="p-time">'+c.lastTime+'</div>';
      html+='</div>';
    });
    list.innerHTML=html;
    if(openId)openChat(openId,contacts.find(function(c){return c.id===openId;})?contacts.find(function(c){return c.id===openId;}).name:'搭子');
  }

  function openChat(receiverId,receiverName){
    currentReceiverId=receiverId;currentReceiverName=receiverName;
    document.querySelectorAll('.partner-item').forEach(function(el){el.classList.remove('active');});
    var pi=document.getElementById('pi_'+receiverId);if(pi)pi.classList.add('active');
    // 清除该搭子的未读角标
    if(pi){var badge=pi.querySelector('.p-badge');if(badge)badge.remove();}
    var col=colorFor(receiverName);
    var area=document.getElementById('chatArea');
    area.innerHTML=
      '<div class="chat-header"><div class="ch-avatar" style="background:'+col+'">'+esc(receiverName).charAt(0)+'</div>'+
      '<div><div class="ch-name">'+esc(receiverName)+'</div><div class="ch-sub">学习搭子</div></div></div>'+
      '<div class="messages" id="msgList"></div>'+
      '<div class="chat-input-area">'+
        '<textarea id="msgInput" placeholder="输入消息，Enter 发送，Shift+Enter 换行" rows="1"></textarea>'+
        '<button class="btn-send" id="sendBtn" onclick="sendMsg()">发送</button>'+
      '</div>';
    document.getElementById('msgInput').addEventListener('keydown',function(e){if(e.key==='Enter'&&!e.shiftKey){e.preventDefault();sendMsg();}});
    loadHistory();
    if(pollTimer)clearInterval(pollTimer);
    pollTimer=setInterval(loadHistory,5000);
  }

  function loadHistory(){
    if(!currentReceiverId)return;
    fetch('chat',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=history&partnerId='+currentReceiverId})
    .then(function(r){return r.json();}).then(function(d){if(d.code===200)renderMessages(d.data||[]);});
  }

  function renderMessages(msgs){
    var list=document.getElementById('msgList');if(!list)return;
    var atBottom=list.scrollHeight-list.scrollTop-list.clientHeight<60;
    if(!msgs.length){list.innerHTML='<div class="chat-empty"><div class="icon">✉️</div><p>发送第一条消息吧</p></div>';return;}
    var html='';
    msgs.forEach(function(m){
      var isSent=m.senderId===ME_ID,cls=isSent?'sent':'recv';
      var name=isSent?ME_NAME:currentReceiverName,col=colorFor(name);
      var t=m.sendTime?m.sendTime.substring(0,16):'';
      html+='<div class="msg '+cls+'"><div class="msg-avatar" style="background:'+col+'">'+name.charAt(0)+'</div>';
      html+='<div><div class="bubble">'+esc(m.content)+'</div><div class="msg-time">'+t+'</div></div></div>';
    });
    list.innerHTML=html;
    if(atBottom||msgs.length<=1)list.scrollTop=list.scrollHeight;
  }

  function sendMsg(){
    var input=document.getElementById('msgInput');if(!input)return;
    var content=input.value.trim();if(!content||!currentReceiverId)return;
    document.getElementById('sendBtn').disabled=true;
    fetch('chat',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=send&receiverId='+currentReceiverId+'&content='+encodeURIComponent(content)})
    .then(function(r){return r.json();}).then(function(d){
      document.getElementById('sendBtn').disabled=false;
      if(d.code===200){input.value='';loadHistory();}
      else{alert(d.message||'发送失败');}
    })
    .catch(function(){document.getElementById('sendBtn').disabled=false;alert('网络错误');});
  }

  function esc(s){return(s||'').replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/\n/g,'<br>');}
  window.addEventListener('beforeunload',function(){if(pollTimer)clearInterval(pollTimer);});

  loadSidebar(initId||null);
</script>
</body>
</html>
