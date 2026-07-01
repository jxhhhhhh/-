<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.campus.studybuddy.model.User" %>
<%
    User currentUser = (User) session.getAttribute("user");
    boolean isLoggedIn = currentUser != null;
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>学习搭子 · StudyBuddy</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Noto+Serif+SC:wght@400;600;700&family=Space+Mono:wght@400;700&display=swap" rel="stylesheet">
<style>
  :root {
    --ink: #1a1008;
    --paper: #f5f0e8;
    --warm: #e8dcc8;
    --accent: #c84b2a;
    --accent2: #2a7a5c;
    --gold: #d4a94a;
    --muted: #8a7a6a;
    --card: #faf7f2;
    --border: #d8cfc0;
  }

  * { margin: 0; padding: 0; box-sizing: border-box; }

  body {
    font-family: 'Noto Serif SC', serif;
    background: var(--paper);
    color: var(--ink);
    min-height: 100vh;
    overflow-x: hidden;
  }

  /* ── NAV ── */
  nav {
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 18px 48px;
    border-bottom: 2px solid var(--ink);
    background: var(--paper);
    position: sticky; top: 0; z-index: 100;
  }
  .logo {
    font-family: 'Space Mono', monospace;
    font-size: 1.1rem;
    font-weight: 700;
    letter-spacing: 0.05em;
    color: var(--ink);
    text-decoration: none;
  }
  .logo span { color: var(--accent); }
  nav ul { display: flex; gap: 36px; list-style: none; }
  nav ul a {
    text-decoration: none;
    color: var(--ink);
    font-size: 0.9rem;
    letter-spacing: 0.04em;
    transition: color 0.2s;
    position: relative;
  }
  nav ul a::after {
    content: '';
    position: absolute;
    bottom: -3px; left: 0;
    width: 0; height: 2px;
    background: var(--accent);
    transition: width 0.25s;
  }
  nav ul a:hover { color: var(--accent); }
  nav ul a:hover::after { width: 100%; }
  .nav-cta {
    background: var(--ink);
    color: var(--paper) !important;
    padding: 8px 20px;
    border-radius: 2px;
    font-size: 0.85rem !important;
    transition: background 0.2s !important;
  }
  .nav-cta:hover { background: var(--accent) !important; }
  .nav-cta::after { display: none !important; }

  /* ── HERO ── */
  .hero {
    display: grid;
    grid-template-columns: 1fr 1fr;
    min-height: calc(100vh - 65px);
    border-bottom: 2px solid var(--ink);
  }
  .hero-left {
    padding: 80px 64px;
    display: flex;
    flex-direction: column;
    justify-content: center;
    border-right: 2px solid var(--ink);
  }
  .hero-tag {
    display: inline-flex;
    align-items: center;
    gap: 8px;
    font-family: 'Space Mono', monospace;
    font-size: 0.75rem;
    letter-spacing: 0.15em;
    text-transform: uppercase;
    color: var(--accent);
    margin-bottom: 32px;
  }
  .hero-tag::before {
    content: '';
    display: inline-block;
    width: 32px; height: 2px;
    background: var(--accent);
  }
  h1 {
    font-size: clamp(2.8rem, 5vw, 4.5rem);
    line-height: 1.1;
    font-weight: 700;
    margin-bottom: 24px;
    letter-spacing: -0.02em;
  }
  h1 em {
    font-style: normal;
    color: var(--accent);
    position: relative;
    display: inline-block;
  }
  h1 em::after {
    content: '';
    position: absolute;
    bottom: 4px; left: 0;
    width: 100%; height: 6px;
    background: var(--gold);
    opacity: 0.4;
    z-index: -1;
  }
  .hero-desc {
    font-size: 1.05rem;
    line-height: 1.8;
    color: var(--muted);
    max-width: 440px;
    margin-bottom: 48px;
  }
  .hero-btns {
    display: flex;
    gap: 16px;
    flex-wrap: wrap;
  }
  .btn-primary {
    background: var(--accent);
    color: white;
    border: 2px solid var(--accent);
    padding: 14px 32px;
    font-family: 'Noto Serif SC', serif;
    font-size: 1rem;
    cursor: pointer;
    transition: all 0.2s;
    border-radius: 2px;
    text-decoration: none;
    display: inline-block;
  }
  .btn-primary:hover {
    background: transparent;
    color: var(--accent);
  }
  .btn-outline {
    background: transparent;
    color: var(--ink);
    border: 2px solid var(--ink);
    padding: 14px 32px;
    font-family: 'Noto Serif SC', serif;
    font-size: 1rem;
    cursor: pointer;
    transition: all 0.2s;
    border-radius: 2px;
    text-decoration: none;
    display: inline-block;
  }
  .btn-outline:hover {
    background: var(--ink);
    color: var(--paper);
  }
  .hero-right {
    background: var(--warm);
    padding: 64px;
    display: flex;
    align-items: center;
    justify-content: center;
    position: relative;
    overflow: hidden;
  }
  .hero-right::before {
    content: '';
    position: absolute;
    top: -60px; right: -60px;
    width: 300px; height: 300px;
    border: 60px solid var(--border);
    border-radius: 50%;
    opacity: 0.5;
  }
  .hero-right::after {
    content: '';
    position: absolute;
    bottom: -30px; left: -30px;
    width: 160px; height: 160px;
    border: 30px solid var(--gold);
    opacity: 0.25;
  }

  /* match card floating */
  .match-card-wrap {
    position: relative;
    z-index: 2;
  }
  .match-card {
    background: var(--card);
    border: 2px solid var(--ink);
    padding: 28px 32px;
    width: 320px;
    box-shadow: 8px 8px 0 var(--ink);
    animation: float 4s ease-in-out infinite;
  }
  @keyframes float {
    0%, 100% { transform: translateY(0); }
    50% { transform: translateY(-12px); }
  }
  .card-avatar {
    width: 48px; height: 48px;
    background: var(--accent2);
    border-radius: 50%;
    display: flex; align-items: center; justify-content: center;
    color: white; font-size: 1.2rem;
    font-weight: 700;
    margin-bottom: 12px;
  }
  .card-name { font-size: 1.05rem; font-weight: 700; margin-bottom: 4px; }
  .card-dept { font-size: 0.8rem; color: var(--muted); margin-bottom: 14px; }
  .card-tags { display: flex; flex-wrap: wrap; gap: 6px; margin-bottom: 16px; }
  .tag {
    font-size: 0.72rem;
    padding: 3px 10px;
    border: 1.5px solid var(--ink);
    border-radius: 100px;
    font-family: 'Space Mono', monospace;
    background: white;
  }
  .tag.accent { background: var(--accent); color: white; border-color: var(--accent); }
  .tag.green { background: var(--accent2); color: white; border-color: var(--accent2); }
  .match-score {
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding-top: 14px;
    border-top: 1.5px solid var(--border);
  }
  .score-label { font-size: 0.75rem; color: var(--muted); font-family: 'Space Mono', monospace; }
  .score-val { font-size: 1.4rem; font-weight: 700; color: var(--accent); }
  .match-card-small {
    background: var(--card);
    border: 2px solid var(--ink);
    padding: 16px 20px;
    width: 200px;
    box-shadow: 5px 5px 0 var(--ink);
    position: absolute;
    bottom: -30px; right: -50px;
    animation: float2 4s ease-in-out 1.5s infinite;
  }
  @keyframes float2 {
    0%, 100% { transform: translateY(0) rotate(3deg); }
    50% { transform: translateY(-8px) rotate(3deg); }
  }
  .small-row {
    display: flex; align-items: center; gap: 10px;
  }
  .small-avatar {
    width: 32px; height: 32px;
    background: var(--gold);
    border-radius: 50%;
    display: flex; align-items: center; justify-content: center;
    font-size: 0.8rem; font-weight: 700;
  }
  .small-info { font-size: 0.75rem; }
  .small-info strong { display: block; }
  .small-info span { color: var(--muted); }

  /* ── STATS ── */
  .stats {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    border-bottom: 2px solid var(--ink);
  }
  .stat-item {
    padding: 40px 48px;
    border-right: 2px solid var(--ink);
    transition: background 0.2s;
  }
  .stat-item:last-child { border-right: none; }
  .stat-item:hover { background: var(--warm); }
  .stat-num {
    font-size: 2.8rem;
    font-weight: 700;
    color: var(--accent);
    line-height: 1;
    font-family: 'Space Mono', monospace;
    margin-bottom: 6px;
  }
  .stat-label { font-size: 0.85rem; color: var(--muted); }

  /* ── SECTION TITLE ── */
  .section-header {
    display: flex;
    align-items: baseline;
    gap: 20px;
    padding: 64px 64px 40px;
    border-bottom: 1px solid var(--border);
  }
  .section-num {
    font-family: 'Space Mono', monospace;
    font-size: 0.75rem;
    color: var(--muted);
    letter-spacing: 0.1em;
  }
  .section-title {
    font-size: 2rem;
    font-weight: 700;
    letter-spacing: -0.02em;
  }
  .section-subtitle {
    margin-left: auto;
    font-size: 0.85rem;
    color: var(--muted);
    max-width: 320px;
    text-align: right;
    line-height: 1.6;
  }

  /* ── HOW IT WORKS ── */
  .how-section {
    border-bottom: 2px solid var(--ink);
  }
  .steps-grid {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
  }
  .step-item {
    padding: 40px 48px;
    border-right: 2px solid var(--ink);
    position: relative;
    overflow: hidden;
    transition: background 0.25s;
  }
  .step-item:last-child { border-right: none; }
  .step-item:hover { background: var(--warm); }
  .step-num-bg {
    position: absolute;
    top: -20px; right: -10px;
    font-size: 8rem;
    font-weight: 700;
    color: var(--ink);
    opacity: 0.04;
    font-family: 'Space Mono', monospace;
    line-height: 1;
    pointer-events: none;
  }
  .step-icon {
    width: 48px; height: 48px;
    background: var(--ink);
    border-radius: 2px;
    display: flex; align-items: center; justify-content: center;
    font-size: 1.4rem;
    margin-bottom: 20px;
  }
  .step-title {
    font-size: 1.05rem;
    font-weight: 700;
    margin-bottom: 10px;
  }
  .step-desc { font-size: 0.85rem; color: var(--muted); line-height: 1.7; }

  /* ── FEATURES ── */
  .features-section {
    border-bottom: 2px solid var(--ink);
  }
  .features-grid {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
  }
  .feature-card {
    padding: 48px;
    border-right: 2px solid var(--ink);
    border-bottom: 2px solid var(--ink);
    transition: background 0.2s;
    cursor: default;
  }
  .feature-card:nth-child(3n) { border-right: none; }
  .feature-card:nth-child(4), .feature-card:nth-child(5), .feature-card:nth-child(6) { border-bottom: none; }
  .feature-card:hover { background: var(--warm); }
  .feature-icon {
    font-size: 2rem;
    margin-bottom: 20px;
    display: block;
  }
  .feature-title {
    font-size: 1.15rem;
    font-weight: 700;
    margin-bottom: 12px;
  }
  .feature-desc { font-size: 0.85rem; color: var(--muted); line-height: 1.8; }

  /* ── DEMAND LIST ── */
  .demands-section {
    border-bottom: 2px solid var(--ink);
  }
  .demands-grid {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 0;
  }
  .demand-card {
    border-right: 2px solid var(--ink);
    border-bottom: 2px solid var(--ink);
    padding: 32px 36px;
    transition: background 0.2s;
    cursor: pointer;
  }
  .demand-card:nth-child(3n) { border-right: none; }
  .demand-card:hover { background: var(--warm); }
  .demand-header {
    display: flex;
    align-items: center;
    gap: 12px;
    margin-bottom: 16px;
  }
  .d-avatar {
    width: 40px; height: 40px;
    border-radius: 50%;
    display: flex; align-items: center; justify-content: center;
    font-weight: 700; color: white;
    font-size: 0.9rem;
    flex-shrink: 0;
  }
  .d-info strong { display: block; font-size: 0.95rem; }
  .d-info span { font-size: 0.75rem; color: var(--muted); }
  .d-subject {
    font-size: 0.75rem;
    font-family: 'Space Mono', monospace;
    padding: 4px 12px;
    border: 1.5px solid var(--ink);
    display: inline-block;
    margin-bottom: 12px;
    border-radius: 2px;
  }
  .d-goal { font-size: 0.88rem; color: var(--muted); line-height: 1.65; margin-bottom: 16px; }
  .d-meta {
    display: flex;
    gap: 16px;
    font-size: 0.75rem;
    color: var(--muted);
    font-family: 'Space Mono', monospace;
  }

  /* ── MATCH DEMO ── */
  .match-section {
    border-bottom: 2px solid var(--ink);
    display: grid;
    grid-template-columns: 1fr 1fr;
  }
  .match-left {
    padding: 64px;
    border-right: 2px solid var(--ink);
    display: flex;
    flex-direction: column;
    justify-content: center;
  }
  .match-left h2 {
    font-size: 2.2rem;
    font-weight: 700;
    margin-bottom: 20px;
    line-height: 1.2;
  }
  .match-left p {
    font-size: 0.95rem;
    color: var(--muted);
    line-height: 1.8;
    margin-bottom: 32px;
  }
  .algo-bars { margin-bottom: 36px; }
  .algo-bar {
    display: flex;
    align-items: center;
    gap: 16px;
    margin-bottom: 16px;
  }
  .algo-label { font-size: 0.8rem; width: 80px; flex-shrink: 0; }
  .bar-track {
    flex: 1;
    height: 8px;
    background: var(--border);
    border-radius: 4px;
    overflow: hidden;
  }
  .bar-fill {
    height: 100%;
    background: var(--accent);
    border-radius: 4px;
    transition: width 1s ease;
  }
  .bar-fill.green { background: var(--accent2); }
  .bar-fill.gold { background: var(--gold); }
  .algo-pct { font-size: 0.8rem; font-family: 'Space Mono', monospace; width: 36px; }
  .match-right {
    padding: 64px;
    background: var(--warm);
    display: flex;
    flex-direction: column;
    gap: 16px;
    justify-content: center;
  }
  .match-result-card {
    background: var(--card);
    border: 2px solid var(--ink);
    padding: 20px 24px;
    display: flex;
    align-items: center;
    gap: 16px;
    box-shadow: 4px 4px 0 var(--border);
    transition: box-shadow 0.2s, transform 0.2s;
    cursor: pointer;
  }
  .match-result-card:hover {
    box-shadow: 6px 6px 0 var(--ink);
    transform: translate(-2px, -2px);
  }
  .mr-avatar {
    width: 44px; height: 44px;
    border-radius: 50%;
    display: flex; align-items: center; justify-content: center;
    font-weight: 700; color: white;
    flex-shrink: 0;
  }
  .mr-info { flex: 1; }
  .mr-info strong { display: block; font-size: 0.95rem; margin-bottom: 4px; }
  .mr-tags { display: flex; gap: 6px; flex-wrap: wrap; }
  .mr-score {
    font-family: 'Space Mono', monospace;
    font-size: 1.3rem;
    font-weight: 700;
    color: var(--accent);
  }

  /* ── CTA ── */
  .cta-section {
    padding: 100px 64px;
    text-align: center;
    border-bottom: 2px solid var(--ink);
    background: var(--ink);
    color: var(--paper);
    position: relative;
    overflow: hidden;
  }
  .cta-section::before {
    content: '搭子';
    position: absolute;
    font-size: 20rem;
    font-weight: 700;
    opacity: 0.04;
    top: -60px; left: 50%;
    transform: translateX(-50%);
    white-space: nowrap;
    letter-spacing: -0.05em;
  }
  .cta-section h2 {
    font-size: 3rem;
    font-weight: 700;
    margin-bottom: 16px;
    position: relative;
  }
  .cta-section h2 span { color: var(--gold); }
  .cta-section p {
    font-size: 1rem;
    opacity: 0.6;
    margin-bottom: 40px;
    position: relative;
  }
  .cta-btns {
    display: flex;
    gap: 16px;
    justify-content: center;
    position: relative;
  }
  .btn-white {
    background: var(--paper);
    color: var(--ink);
    border: 2px solid var(--paper);
    padding: 14px 40px;
    font-family: 'Noto Serif SC', serif;
    font-size: 1rem;
    cursor: pointer;
    border-radius: 2px;
    transition: all 0.2s;
    text-decoration: none;
    display: inline-block;
  }
  .btn-white:hover {
    background: var(--gold);
    border-color: var(--gold);
  }
  .btn-ghost-white {
    background: transparent;
    color: var(--paper);
    border: 2px solid rgba(255,255,255,0.4);
    padding: 14px 40px;
    font-family: 'Noto Serif SC', serif;
    font-size: 1rem;
    cursor: pointer;
    border-radius: 2px;
    transition: all 0.2s;
    text-decoration: none;
    display: inline-block;
  }
  .btn-ghost-white:hover { border-color: var(--paper); }

  /* ── FOOTER ── */
  footer {
    display: grid;
    grid-template-columns: 2fr 1fr 1fr 1fr;
    gap: 0;
    border-top: 2px solid var(--ink);
    padding: 64px;
  }
  .footer-brand .logo { font-size: 1.2rem; margin-bottom: 16px; display: block; }
  .footer-brand p { font-size: 0.82rem; color: var(--muted); line-height: 1.7; max-width: 260px; }
  .footer-col h4 { font-size: 0.8rem; font-weight: 700; letter-spacing: 0.1em; text-transform: uppercase; margin-bottom: 16px; }
  .footer-col ul { list-style: none; }
  .footer-col ul li { margin-bottom: 10px; }
  .footer-col ul li a {
    font-size: 0.82rem;
    color: var(--muted);
    text-decoration: none;
    transition: color 0.2s;
  }
  .footer-col ul li a:hover { color: var(--accent); }
  .footer-bottom {
    border-top: 1px solid var(--border);
    padding: 24px 64px;
    display: flex;
    justify-content: space-between;
    align-items: center;
  }
  .footer-bottom p { font-size: 0.78rem; color: var(--muted); }

  /* ── MODALS ── */
  .modal-overlay {
    display: none;
    position: fixed;
    inset: 0;
    background: rgba(26,16,8,0.7);
    z-index: 200;
    align-items: center;
    justify-content: center;
  }
  .modal-overlay.active { display: flex; }
  .modal {
    background: var(--paper);
    border: 2px solid var(--ink);
    box-shadow: 12px 12px 0 var(--ink);
    width: min(480px, 95vw);
    max-height: 90vh;
    overflow-y: auto;
    animation: modalIn 0.25s ease;
  }
  @keyframes modalIn {
    from { transform: translateY(20px); opacity: 0; }
    to { transform: none; opacity: 1; }
  }
  .modal-header {
    padding: 24px 32px;
    border-bottom: 2px solid var(--ink);
    display: flex;
    justify-content: space-between;
    align-items: center;
  }
  .modal-header h3 { font-size: 1.2rem; font-weight: 700; }
  .modal-close {
    background: none; border: none; cursor: pointer;
    font-size: 1.4rem; color: var(--muted);
    line-height: 1;
    transition: color 0.2s;
  }
  .modal-close:hover { color: var(--accent); }
  .modal-body { padding: 32px; }
  .form-group { margin-bottom: 20px; }
  .form-group label {
    display: block;
    font-size: 0.82rem;
    font-weight: 700;
    letter-spacing: 0.06em;
    margin-bottom: 8px;
  }
  .form-group input, .form-group select, .form-group textarea {
    width: 100%;
    border: 2px solid var(--ink);
    background: var(--card);
    padding: 10px 14px;
    font-family: 'Noto Serif SC', serif;
    font-size: 0.9rem;
    border-radius: 2px;
    outline: none;
    transition: border-color 0.2s;
  }
  .form-group input:focus, .form-group select:focus, .form-group textarea:focus {
    border-color: var(--accent);
  }
  .form-row { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
  .tag-grid { display: flex; flex-wrap: wrap; gap: 8px; }
  .tag-check { display: none; }
  .tag-label {
    font-size: 0.78rem;
    padding: 5px 14px;
    border: 1.5px solid var(--ink);
    border-radius: 100px;
    cursor: pointer;
    transition: all 0.15s;
    user-select: none;
  }
  .tag-check:checked + .tag-label {
    background: var(--accent);
    color: white;
    border-color: var(--accent);
  }
  .modal-footer {
    padding: 20px 32px;
    border-top: 2px solid var(--ink);
    display: flex;
    gap: 12px;
    justify-content: flex-end;
  }

  /* scrollbar */
  ::-webkit-scrollbar { width: 6px; }
  ::-webkit-scrollbar-track { background: var(--warm); }
  ::-webkit-scrollbar-thumb { background: var(--muted); border-radius: 3px; }

  /* animations on load */
  .fade-up {
    opacity: 0;
    transform: translateY(24px);
    animation: fadeUp 0.6s ease forwards;
  }
  @keyframes fadeUp {
    to { opacity: 1; transform: none; }
  }
  .fade-up:nth-child(1) { animation-delay: 0.1s; }
  .fade-up:nth-child(2) { animation-delay: 0.2s; }
  .fade-up:nth-child(3) { animation-delay: 0.3s; }
  .fade-up:nth-child(4) { animation-delay: 0.4s; }

  .error-msg {
    color: var(--accent);
    font-size: 0.85rem;
    margin-top: 8px;
    display: none;
  }
  .error-msg.show { display: block; }
</style>
</head>
<body>

<!-- NAV -->
<nav>
  <a href="index.jsp" class="logo">Study<span>Buddy</span></a>
  <ul>
    <li><a href="#how">如何使用</a></li>
    <li><a href="#demands">学习需求</a></li>
    <li><a href="#match">智能匹配</a></li>
    <% if (isLoggedIn) { %>
      <li><a href="demands.jsp" class="nav-cta">需求广场</a></li>
      <li><a href="profile.jsp" class="nav-cta">个人中心</a></li>
      <li><a href="user?action=logout" class="nav-cta" onclick="doLogout(event)">退出</a></li>
    <% } else { %>
      <li><a href="#" onclick="openModal('loginModal')" class="nav-cta">登录 / 注册</a></li>
    <% } %>
  </ul>
</nav>

<!-- HERO -->
<section class="hero">
  <div class="hero-left">
    <div class="hero-tag">校园学习搭子匹配平台</div>
    <h1>找到你的<br><em>最佳搭子</em><br>一起进步</h1>
    <p class="hero-desc">基于学科偏好、时间安排与学习目标的智能匹配算法，帮你在几秒内找到最契合的学习伙伴。</p>
    <div class="hero-btns">
      <% if (isLoggedIn) { %>
        <a href="demands.jsp" class="btn-primary">浏览需求 →</a>
        <a href="publish.jsp" class="btn-outline">发布需求</a>
      <% } else { %>
        <button class="btn-primary" onclick="openModal('registerModal')">立即加入 →</button>
        <button class="btn-outline" onclick="openModal('loginModal')">发布需求</button>
      <% } %>
    </div>
  </div>
  <div class="hero-right">
    <div class="match-card-wrap">
      <div class="match-card">
        <div class="card-avatar">李</div>
        <div class="card-name">李晓雯</div>
        <div class="card-dept">计算机学院 · 大三</div>
        <div class="card-tags">
          <span class="tag accent">算法</span>
          <span class="tag">数据结构</span>
          <span class="tag green">早自习</span>
        </div>
        <div class="match-score">
          <span class="score-label">匹配度</span>
          <span class="score-val">92%</span>
        </div>
      </div>
      <div class="match-card-small">
        <div class="small-row">
          <div class="small-avatar">何</div>
          <div class="small-info">
            <strong>何俊杰</strong>
            <span>软件工程 · 大二</span>
          </div>
        </div>
      </div>
    </div>
  </div>
</section>

<!-- STATS -->
<section class="stats">
  <div class="stat-item">
    <div class="stat-num" id="statUsers">—</div>
    <div class="stat-label">注册学生</div>
  </div>
  <div class="stat-item">
    <div class="stat-num" id="statDemands">—</div>
    <div class="stat-label">活跃需求</div>
  </div>
  <div class="stat-item">
    <div class="stat-num" id="statMatch">—</div>
    <div class="stat-label">匹配成功</div>
  </div>
  <div class="stat-item">
    <div class="stat-num" id="statGroups">—</div>
    <div class="stat-label">学习小组</div>
  </div>
</section>

<!-- HOW IT WORKS -->
<section class="how-section" id="how">
  <div class="section-header">
    <span class="section-num">01</span>
    <h2 class="section-title">四步找到搭子</h2>
    <p class="section-subtitle">从注册到匹配成功，平均不超过 5 分钟</p>
  </div>
  <div class="steps-grid">
    <div class="step-item">
      <div class="step-num-bg">01</div>
      <div class="step-icon">🎓</div>
      <div class="step-title">注册账号</div>
      <p class="step-desc">填写学号、院系、年级，选择你擅长或想提升的学科标签，设定学习时间偏好。</p>
    </div>
    <div class="step-item">
      <div class="step-num-bg">02</div>
      <div class="step-icon">📋</div>
      <div class="step-title">发布需求</div>
      <p class="step-desc">描述你的学习目标、可用时间段和偏好地点，让算法掌握你的真实诉求。</p>
    </div>
    <div class="step-item">
      <div class="step-num-bg">03</div>
      <div class="step-icon">⚡</div>
      <div class="step-title">智能推荐</div>
      <p class="step-desc">系统综合学科相似度 30%、时间契合度 30%、地点偏好 20%、信誉评分 20% 计算匹配度。</p>
    </div>
    <div class="step-item">
      <div class="step-num-bg">04</div>
      <div class="step-icon">💬</div>
      <div class="step-title">聊天评价</div>
      <p class="step-desc">接受请求后即可在线聊天，学习结束后互相评分，共同维护社区信誉生态。</p>
    </div>
  </div>
</section>

<!-- FEATURES -->
<section class="features-section" id="features">
  <div class="section-header">
    <span class="section-num">02</span>
    <h2 class="section-title">核心功能</h2>
    <p class="section-subtitle">六大模块，覆盖学习搭子的完整生命周期</p>
  </div>
  <div class="features-grid">
    <div class="feature-card">
      <span class="feature-icon">🤖</span>
      <div class="feature-title">智能匹配推荐</div>
      <p class="feature-desc">多维度加权算法，综合学科、时间、位置、信誉四项指标，为你量身推荐最合适的搭子候选人。</p>
    </div>
    <div class="feature-card">
      <span class="feature-icon">📝</span>
      <div class="feature-title">学习需求广场</div>
      <p class="feature-desc">发布你的学习目标和时间安排，或浏览其他同学的需求，主动发起匹配请求。</p>
    </div>
    <div class="feature-card">
      <span class="feature-icon">💬</span>
      <div class="feature-title">即时在线聊天</div>
      <p class="feature-desc">匹配成功后一键开聊，方便讨论学习计划、分享资料、协调时间地点。</p>
    </div>
    <div class="feature-card">
      <span class="feature-icon">👥</span>
      <div class="feature-title">学习小组</div>
      <p class="feature-desc">创建或加入学习小组，组队刷题、讨论项目、一起备考，学习路上不孤单。</p>
    </div>
    <div class="feature-card">
      <span class="feature-icon">⭐</span>
      <div class="feature-title">评价反馈体系</div>
      <p class="feature-desc">学习结束后双向评分与文字点评，真实反映搭子质量，帮助你做出更好的选择。</p>
    </div>
    <div class="feature-card">
      <span class="feature-icon">🎯</span>
      <div class="feature-title">信誉积分系统</div>
      <p class="feature-desc">每次合作后的评分自动累计为信誉度，高信誉用户在匹配算法中获得更高权重。</p>
    </div>
  </div>
</section>

<!-- DEMAND LIST (动态加载) -->
<section class="demands-section" id="demands">
  <div class="section-header">
    <span class="section-num">03</span>
    <h2 class="section-title">最新学习需求</h2>
    <p class="section-subtitle">正在等待搭子的同学</p>
  </div>
  <div class="demands-grid" id="homeDemandsGrid">
    <div class="demand-card" style="text-align:center;color:var(--muted);padding:48px;cursor:default;" onclick="">⏳ 加载中…</div>
  </div>
</section>

<!-- MATCH ALGO -->
<section class="match-section" id="match">
  <div class="match-left">
    <h2>算法如何<br>计算匹配度？</h2>
    <p>系统从四个维度综合评估你与候选搭子的契合程度，生成一个 0–100 的综合匹配分数。</p>
    <div class="algo-bars">
      <div class="algo-bar">
        <span class="algo-label">学科相似</span>
        <div class="bar-track"><div class="bar-fill" style="width:75%"></div></div>
        <span class="algo-pct">30%</span>
      </div>
      <div class="algo-bar">
        <span class="algo-label">时间契合</span>
        <div class="bar-track"><div class="bar-fill green" style="width:75%"></div></div>
        <span class="algo-pct">30%</span>
      </div>
      <div class="algo-bar">
        <span class="algo-label">地点偏好</span>
        <div class="bar-track"><div class="bar-fill gold" style="width:50%"></div></div>
        <span class="algo-pct">20%</span>
      </div>
      <div class="algo-bar">
        <span class="algo-label">信誉评分</span>
        <div class="bar-track"><div class="bar-fill" style="width:50%"></div></div>
        <span class="algo-pct">20%</span>
      </div>
    </div>
    <% if (isLoggedIn) { %>
      <a href="demands.jsp" class="btn-primary">开始匹配 →</a>
    <% } else { %>
      <button class="btn-primary" onclick="openModal('registerModal')">开始匹配 →</button>
    <% } %>
  </div>
  <div class="match-right">
    <p style="font-size:0.78rem;color:var(--muted);font-family:'Space Mono',monospace;letter-spacing:0.08em;margin-bottom:8px;">为你推荐的搭子</p>
    <div class="match-result-card" onclick="window.location.href='demands.jsp'">
      <div class="mr-avatar" style="background:#c84b2a">李</div>
      <div class="mr-info">
        <strong>李晓雯 · 计算机学院</strong>
        <div class="mr-tags">
          <span class="tag accent">算法</span>
          <span class="tag">早自习</span>
        </div>
      </div>
      <span class="mr-score">92%</span>
    </div>
    <div class="match-result-card" onclick="window.location.href='demands.jsp'">
      <div class="mr-avatar" style="background:#2a7a5c">何</div>
      <div class="mr-info">
        <strong>何俊杰 · 软件工程</strong>
        <div class="mr-tags">
          <span class="tag green">数据结构</span>
          <span class="tag">图书馆</span>
        </div>
      </div>
      <span class="mr-score">87%</span>
    </div>
    <div class="match-result-card" onclick="window.location.href='demands.jsp'">
      <div class="mr-avatar" style="background:#d4a94a">孙</div>
      <div class="mr-info">
        <strong>孙晓燕 · 信息安全</strong>
        <div class="mr-tags">
          <span class="tag">编程</span>
          <span class="tag">下午场</span>
        </div>
      </div>
      <span class="mr-score">81%</span>
    </div>
    <div class="match-result-card" onclick="window.location.href='demands.jsp'">
      <div class="mr-avatar" style="background:#7a5c9c">吴</div>
      <div class="mr-info">
        <strong>吴嘉琪 · 人工智能</strong>
        <div class="mr-tags">
          <span class="tag">机器学习</span>
          <span class="tag">线上可</span>
        </div>
      </div>
      <span class="mr-score">76%</span>
    </div>
  </div>
</section>

<!-- CTA -->
<section class="cta-section">
  <h2>准备好找到你的<span>最强搭子</span>了吗？</h2>
  <p>现在注册，开启你的高效学习旅程</p>
  <div class="cta-btns">
    <% if (isLoggedIn) { %>
      <a href="demands.jsp" class="btn-white">浏览需求</a>
      <a href="publish.jsp" class="btn-ghost-white">发布需求</a>
    <% } else { %>
      <button class="btn-white" onclick="openModal('registerModal')">免费注册</button>
      <button class="btn-ghost-white" onclick="openModal('loginModal')">已有账号？登录</button>
    <% } %>
  </div>
</section>

<!-- FOOTER -->
<footer>
  <div class="footer-brand">
    <a href="index.jsp" class="logo">Study<span>Buddy</span></a>
    <p>校园学习搭子匹配平台，致力于帮助大学生找到志同道合的学习伙伴，共同进步。</p>
  </div>
  <div class="footer-col">
    <h4>功能</h4>
    <ul>
      <li><a href="publish.jsp">发布需求</a></li>
      <li><a href="match.jsp">智能匹配</a></li>
      <li><a href="group.jsp">学习小组</a></li>
      <li><a href="chat.jsp">即时聊天</a></li>
    </ul>
  </div>
  <div class="footer-col">
    <h4>学科</h4>
    <ul>
      <li><a href="demands.jsp">数学</a></li>
      <li><a href="demands.jsp">编程</a></li>
      <li><a href="demands.jsp">英语</a></li>
      <li><a href="demands.jsp">考研</a></li>
    </ul>
  </div>
  <div class="footer-col">
    <h4>帮助</h4>
    <ul>
      <li><a href="#how">使用指南</a></li>
      <li><a href="profile.jsp">个人中心</a></li>
    </ul>
  </div>
</footer>
<div class="footer-bottom">
  <p>© 2026 StudyBuddy 校园学习搭子匹配系统</p>
  <p style="font-family:'Space Mono',monospace;font-size:0.72rem;color:var(--muted)">VERSION 1.0 · 软件建模技术课程项目</p>
</div>

<!-- LOGIN MODAL -->
<div class="modal-overlay" id="loginModal">
  <div class="modal">
    <div class="modal-header">
      <h3>登录账号</h3>
      <button class="modal-close" onclick="closeModal('loginModal')">✕</button>
    </div>
    <div class="modal-body">
      <div class="form-group">
        <label>学号</label>
        <input type="text" id="loginUsername" placeholder="请输入你的学号">
      </div>
      <div class="form-group">
        <label>密码</label>
        <input type="password" id="loginPassword" placeholder="请输入密码">
      </div>
      <div class="error-msg" id="loginError"></div>
    </div>
    <div class="modal-footer">
      <button type="button" class="btn-outline" onclick="closeModal('loginModal');openModal('registerModal')">没有账号？注册</button>
      <button type="button" class="btn-primary" id="loginSubmitBtn" onclick="doLogin()">登录</button>
    </div>
  </div>
</div>

<!-- REGISTER MODAL -->
<div class="modal-overlay" id="registerModal">
  <div class="modal">
    <div class="modal-header">
      <h3>创建账号</h3>
      <button class="modal-close" onclick="closeModal('registerModal')">✕</button>
    </div>
    <div class="modal-body">
      <div class="form-row">
        <div class="form-group">
          <label>学号</label>
          <input type="text" id="regUsername" placeholder="2021001001" required>
        </div>
        <div class="form-group">
          <label>姓名</label>
          <input type="text" id="regName" placeholder="真实姓名" required>
        </div>
      </div>
      <div class="form-row">
        <div class="form-group">
          <label>院系</label>
          <select id="regDept">
            <option value="">请选择院系</option>
            <option>计算机学院</option><option>软件工程学院</option>
            <option>数学学院</option><option>英语学院</option>
            <option>物理学院</option><option>经济学院</option>
            <option>信息安全学院</option><option>人工智能学院</option>
            <option>其他</option>
          </select>
        </div>
        <div class="form-group">
          <label>年级</label>
          <select id="regGrade">
            <option value="">请选择年级</option>
            <option>大一</option><option>大二</option>
            <option>大三</option><option>大四</option>
            <option>研一</option><option>研二</option><option>研三</option>
          </select>
        </div>
      </div>
      <div class="form-group">
        <label>感兴趣的学科</label>
        <div class="tag-grid">
          <input type="checkbox" id="t1" value="Java" class="tag-check"><label for="t1" class="tag-label">Java</label>
          <input type="checkbox" id="t2" value="Python" class="tag-check"><label for="t2" class="tag-label">Python</label>
          <input type="checkbox" id="t3" value="算法" class="tag-check"><label for="t3" class="tag-label">算法</label>
          <input type="checkbox" id="t4" value="数据结构" class="tag-check"><label for="t4" class="tag-label">数据结构</label>
          <input type="checkbox" id="t5" value="机器学习" class="tag-check"><label for="t5" class="tag-label">机器学习</label>
          <input type="checkbox" id="t6" value="数学" class="tag-check"><label for="t6" class="tag-label">数学</label>
          <input type="checkbox" id="t7" value="英语" class="tag-check"><label for="t7" class="tag-label">英语</label>
          <input type="checkbox" id="t8" value="物理" class="tag-check"><label for="t8" class="tag-label">物理</label>
          <input type="checkbox" id="t9" value="竞赛" class="tag-check"><label for="t9" class="tag-label">竞赛</label>
          <input type="checkbox" id="t10" value="考研" class="tag-check"><label for="t10" class="tag-label">考研</label>
        </div>
      </div>
      <div class="form-row">
        <div class="form-group">
          <label>密码</label>
          <input type="password" id="regPassword" placeholder="至少 6 位" required>
        </div>
        <div class="form-group">
          <label>确认密码</label>
          <input type="password" id="regConfirmPwd" placeholder="再输一次" required>
        </div>
      </div>
      <div class="error-msg" id="registerError"></div>
    </div>
    <div class="modal-footer">
      <button type="button" class="btn-outline" onclick="closeModal('registerModal');openModal('loginModal')">已有账号</button>
      <button type="button" class="btn-primary" id="regSubmitBtn" onclick="doRegister()">注册 →</button>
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
        setTimeout(function() { window.location.reload(); }, 1500);
      });
  }
  function openModal(id) {
    document.getElementById(id).classList.add('active');
    document.body.style.overflow = 'hidden';
  }
  function closeModal(id) {
    document.getElementById(id).classList.remove('active');
    document.body.style.overflow = '';
    var err = document.getElementById(id + 'Error');
    if (err) { err.textContent = ''; err.style.display = 'none'; }
  }
  document.querySelectorAll('.modal-overlay').forEach(function(overlay) {
    overlay.addEventListener('click', function(e) {
      if (e.target === overlay) closeModal(overlay.id);
    });
  });

  function showErr(id, msg) {
    var el = document.getElementById(id);
    el.textContent = msg; el.style.display = 'block';
  }

  function doLogin() {
    var u = document.getElementById('loginUsername').value.trim();
    var p = document.getElementById('loginPassword').value;
    if (!u || !p) { showErr('loginError', '请填写学号和密码'); return; }
    var btn = document.getElementById('loginSubmitBtn');
    btn.textContent = '登录中…'; btn.disabled = true;
    fetch('user', {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: 'action=login&username=' + encodeURIComponent(u) + '&password=' + encodeURIComponent(p)
    })
    .then(function(r) { return r.json(); })
    .then(function(d) {
      if (d.code === 200) {
        window.location.href = 'index.jsp';
      } else {
        showErr('loginError', d.message || '用户名或密码错误');
        btn.textContent = '登录'; btn.disabled = false;
      }
    })
    .catch(function() {
      showErr('loginError', '网络请求失败');
      btn.textContent = '登录'; btn.disabled = false;
    });
  }

  function doRegister() {
    var u = document.getElementById('regUsername').value.trim();
    var n = document.getElementById('regName').value.trim();
    var p = document.getElementById('regPassword').value;
    var c = document.getElementById('regConfirmPwd').value;
    if (!u || !n || !p) { showErr('registerError', '请填写学号、姓名和密码'); return; }
    if (p.length < 6) { showErr('registerError', '密码至少 6 位'); return; }
    if (p !== c) { showErr('registerError', '两次密码不一致'); return; }
    var tags = Array.from(document.querySelectorAll('.tag-check:checked')).map(function(e) { return e.value; }).join(',');
    var btn = document.getElementById('regSubmitBtn');
    btn.textContent = '注册中…'; btn.disabled = true;
    fetch('user', {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({
        action: 'register', username: u, name: n, password: p,
        department: document.getElementById('regDept').value,
        grade: document.getElementById('regGrade').value,
        subjectTags: tags
      }).toString()
    })
    .then(function(r) { return r.json(); })
    .then(function(d) {
      if (d.code === 200) {
        closeModal('registerModal');
        openModal('loginModal');
        document.getElementById('loginUsername').value = u;
      } else {
        showErr('registerError', d.message || '注册失败');
        btn.textContent = '注册 →'; btn.disabled = false;
      }
    })
    .catch(function() {
      showErr('registerError', '网络请求失败');
      btn.textContent = '注册 →'; btn.disabled = false;
    });
  }

  // Enter 触发登录
  document.addEventListener('keydown', function(e) {
    if (e.key === 'Enter') {
      if (document.getElementById('loginModal').classList.contains('active')) doLogin();
      if (document.getElementById('registerModal').classList.contains('active')) doRegister();
    }
  });

  // 动态加载首页统计数据 + 需求列表
  (function(){
    var colors=['#c84b2a','#2a7a5c','#d4a94a','#5c4a8a','#2a5c7a','#7a2a5c','#4a7a2a','#7a5c2a'];
    function colorFor(n){return colors[(n||'?').charCodeAt(0)%colors.length];}
    function esc(s){if(!s)return'';var d=document.createElement('div');d.appendChild(document.createTextNode(s));return d.innerHTML;}

    // 加载需求列表
    fetch('demand',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=list'})
    .then(function(r){return r.json();})
    .then(function(d){
      if(d.code===200&&d.data){
        document.getElementById('statDemands').textContent=d.data.length;
        var list=d.data.slice(0,6);
        var g=document.getElementById('homeDemandsGrid');
        if(!list.length){g.innerHTML='<div class="demand-card" style="text-align:center;color:var(--muted);padding:48px;cursor:default;">暂无需求，<a href="publish.jsp" style="color:var(--accent);font-weight:700;">发布一个</a>吧</div>';return;}
        var html='';
        list.forEach(function(d){
          var uname=d.user?d.user.name:'同学';
          var udept=d.user?(d.user.department||''):'';
          var ugrade=d.user?(d.user.grade||''):'';
          var col=colorFor(uname);
          html+='<div class="demand-card" onclick="window.location.href=\'demands.jsp\'">';
          html+='<div class="demand-header"><div class="d-avatar" style="background:'+col+'">'+esc(uname).charAt(0)+'</div>';
          html+='<div class="d-info"><strong>'+esc(uname)+'</strong><span>'+esc(udept)+(ugrade?' · '+esc(ugrade):'')+'</span></div></div>';
          html+='<span class="d-subject">'+esc(d.subjectTag||'')+'</span>';
          html+='<p class="d-goal">'+esc(d.goal||'')+'</p>';
          html+='<div class="d-meta">';
          if(d.locationPref)html+='<span>📍 '+esc(d.locationPref)+'</span>';
          if(d.schedule)html+='<span>🕑 '+esc(d.schedule)+'</span>';
          html+='</div></div>';
        });
        g.innerHTML=html;
      }
    }).catch(function(){});

    // 从小组列表获取小组数
    fetch('group',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=list'})
    .then(function(r){return r.json();})
    .then(function(d){
      if(d.code===200&&d.data){
        document.getElementById('statGroups').textContent=d.data.length;
      }
    }).catch(function(){});
    // 静态展示（无独立统计接口）
    document.getElementById('statUsers').textContent='—';
    document.getElementById('statMatch').textContent='—';
  })();
</script>
</body>
</html>