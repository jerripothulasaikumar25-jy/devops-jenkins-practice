<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" isELIgnored="true"
    import="java.io.InputStream,java.net.InetAddress,java.text.SimpleDateFormat,java.util.Date,java.util.TimeZone,java.util.jar.Attributes,java.util.jar.Manifest" %>
<%!
    private static String esc(String s) {
        if (s == null) return "";
        StringBuilder b = new StringBuilder(s.length() + 16);
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '&':  b.append("&amp;");  break;
                case '<':  b.append("&lt;");   break;
                case '>':  b.append("&gt;");   break;
                case '"':  b.append("&quot;"); break;
                case '\'': b.append("&#39;");  break;
                default:   b.append(c);
            }
        }
        return b.toString();
    }

    private static String pick(Attributes a, String key, String fallback) {
        String v = (a == null) ? null : a.getValue(key);
        return (v == null || v.trim().isEmpty()) ? fallback : v.trim();
    }
%>
<%
    // The WAR manifest is written by Maven (see pom.xml). Jenkins passes the
    // build number and commit, so this page proves which build is live.
    Attributes attrs = null;
    try (InputStream in = application.getResourceAsStream("/META-INF/MANIFEST.MF")) {
        if (in != null) attrs = new Manifest(in).getMainAttributes();
    } catch (Exception ignored) { }

    String version   = pick(attrs, "Implementation-Version", "dev");
    String build     = pick(attrs, "Build-Number", "local");
    String commit    = pick(attrs, "Git-Commit", "local");
    String builtAt   = pick(attrs, "Build-Time", "not built by Maven");
    String buildLabel  = "local".equals(build)  ? "local build" : "#" + build;
    String commitLabel = "local".equals(commit) ? "HEAD"        : commit;

    String host;
    try { host = InetAddress.getLocalHost().getHostName(); } catch (Exception e) { host = "unknown"; }

    SimpleDateFormat fmt = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss 'UTC'");
    fmt.setTimeZone(TimeZone.getTimeZone("UTC"));
    String served = fmt.format(new Date());

    String ctx = request.getContextPath();
    if (ctx == null || ctx.isEmpty()) ctx = "/";
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>MindCircuit DevOps Lab</title>
<meta name="description" content="A hands-on DevOps lab: Git, Jenkins, Maven and Tomcat wired into one working CI/CD pipeline.">
<link rel="icon" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 32 32'%3E%3Crect width='32' height='32' rx='6' fill='%23E4572E'/%3E%3Cpath d='M8 17l5 5 11-12' fill='none' stroke='%23101820' stroke-width='3.5' stroke-linecap='round' stroke-linejoin='round'/%3E%3C/svg%3E">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Archivo:wdth,wght@62..125,400..900&amp;family=IBM+Plex+Mono:wght@400;500&amp;display=swap">

<style>
:root {
    --ink: #101820;
    --paper: #EEF2F5;
    --panel: #FFFFFF;
    --line: #D3DAE0;
    --slate: #4F5F6E;
    --ember: #E4572E;
    --ember-ink: #B33A14;
    --green: #17744D;

    --console: #0F1B26;
    --c-text: #C9D6E2;
    --c-dim: #7C8FA1;
    --c-ember: #FF8A5C;
    --c-green: #4FD39A;

    --font: "Archivo", "Arial Narrow", Arial, sans-serif;
    --mono: "IBM Plex Mono", ui-monospace, Menlo, Consolas, monospace;
    --wrap: 1120px;
}

* { box-sizing: border-box; margin: 0; padding: 0; }
html { scroll-behavior: smooth; }
body {
    background: var(--paper);
    color: var(--ink);
    font-family: var(--font);
    font-size: 17px;
    line-height: 1.6;
    -webkit-font-smoothing: antialiased;
}
a { color: inherit; }
:focus-visible { outline: 3px solid var(--ember); outline-offset: 3px; border-radius: 3px; }
.wrap { width: min(var(--wrap), 100% - 40px); margin-inline: auto; }

/* ---------- header ---------- */
.top { border-bottom: 1px solid var(--line); }
.top .wrap { display: flex; align-items: center; justify-content: space-between; gap: 24px; padding-block: 18px; flex-wrap: wrap; }
.brand { display: flex; align-items: center; gap: 12px; text-decoration: none; font-weight: 800; font-size: 20px; letter-spacing: -0.01em; }
.brand-mark { width: 30px; height: 30px; border-radius: 7px; background: var(--ember); display: grid; place-items: center; }
.brand-mark svg { width: 18px; height: 18px; }
.brand small { font-weight: 500; color: var(--slate); font-size: 14px; margin-left: 4px; }
nav { display: flex; gap: 26px; flex-wrap: wrap; }
nav a { text-decoration: none; font-weight: 600; font-size: 15px; color: var(--slate); padding-block: 4px; border-bottom: 2px solid transparent; }
nav a:hover { color: var(--ink); border-bottom-color: var(--ember); }

/* ---------- hero ---------- */
.hero { padding-block: clamp(48px, 8vw, 96px); }
.hero .wrap { display: grid; grid-template-columns: minmax(0, 1.05fr) minmax(0, 1fr); gap: clamp(32px, 5vw, 72px); align-items: center; }
h1 {
    font-size: clamp(46px, 7.4vw, 96px);
    line-height: 0.95;
    font-weight: 850;
    letter-spacing: -0.02em;
    font-variation-settings: "wdth" 72;
    font-stretch: 72%;
}
.lede { margin-top: 26px; max-width: 46ch; font-size: 19px; color: var(--slate); }
.actions { margin-top: 32px; display: flex; gap: 12px; flex-wrap: wrap; }
.btn { display: inline-block; text-decoration: none; font-weight: 700; font-size: 16px; padding: 13px 22px; border-radius: 8px; border: 2px solid var(--ink); }
.btn-primary { background: var(--ink); color: #fff; }
.btn-primary:hover { background: #22313f; }
.btn-ghost { background: transparent; color: var(--ink); }
.btn-ghost:hover { background: var(--ink); color: #fff; }

/* ---------- pipeline console (the one bold element) ---------- */
.console { background: var(--console); color: var(--c-text); border-radius: 12px; overflow: hidden; box-shadow: 0 24px 48px -24px rgba(16, 24, 32, 0.55); }
.console-bar { display: flex; align-items: center; justify-content: space-between; gap: 12px; padding: 12px 16px; border-bottom: 1px solid #22344A; font-family: var(--mono); font-size: 13px; color: var(--c-dim); }
.console-bar button { font: inherit; color: var(--c-text); background: transparent; border: 1px solid #34506B; border-radius: 6px; padding: 3px 10px; cursor: pointer; }
.console-bar button:hover { border-color: var(--c-ember); color: var(--c-ember); }
.stages { list-style: none; display: flex; flex-wrap: wrap; gap: 8px; padding: 16px; }
.stages li { font-family: var(--mono); font-size: 13px; padding: 6px 12px; border-radius: 6px; border: 1px solid #34506B; color: var(--c-dim); display: flex; align-items: center; gap: 8px; transition: color .25s, border-color .25s, background .25s; }
.stages li::before { content: ""; width: 8px; height: 8px; border-radius: 50%; background: #34506B; }
.stages li[data-state="running"] { color: var(--c-ember); border-color: var(--c-ember); }
.stages li[data-state="running"]::before { background: var(--c-ember); animation: pulse 0.8s ease-in-out infinite alternate; }
.stages li[data-state="pass"] { color: var(--c-green); border-color: #1D6B4C; background: rgba(79, 211, 154, 0.08); }
.stages li[data-state="pass"]::before { background: var(--c-green); }
.stages li.planned { border-style: dashed; opacity: 0.7; }
.stage-group { padding: 0 16px; font-family: var(--mono); font-size: 12px; color: var(--c-dim); }
.stage-group + .stages { padding-top: 8px; }
@keyframes pulse { from { opacity: 0.35; } to { opacity: 1; } }
.log { font-family: var(--mono); font-size: 13px; line-height: 1.7; padding: 4px 16px 18px; min-height: 236px; border-top: 1px solid #22344A; margin-top: 4px; padding-top: 14px; }
.log div { white-space: pre-wrap; word-break: break-word; }
.log .dim { color: var(--c-dim); }
.log .ok { color: var(--c-green); }
.log .tag { color: var(--c-ember); }

/* ---------- sections ---------- */
section.block { border-top: 1px solid var(--line); padding-block: clamp(48px, 7vw, 88px); }
section.block .wrap { display: grid; grid-template-columns: minmax(0, 0.8fr) minmax(0, 2fr); gap: clamp(28px, 5vw, 72px); }
h2 { font-size: clamp(30px, 3.6vw, 44px); line-height: 1.05; font-weight: 800; letter-spacing: -0.015em; font-variation-settings: "wdth" 80; font-stretch: 80%; }
.intro { margin-top: 14px; color: var(--slate); max-width: 34ch; }

/* live facts */
dl.facts { background: var(--panel); border: 1px solid var(--line); border-radius: 10px; }
dl.facts > div { display: grid; grid-template-columns: minmax(130px, 0.7fr) 2fr; gap: 16px; padding: 14px 20px; border-top: 1px solid var(--line); }
dl.facts > div:first-child { border-top: 0; }
dl.facts dt { color: var(--slate); font-weight: 600; font-size: 15px; }
dl.facts dd { font-family: var(--mono); font-size: 14.5px; overflow-wrap: anywhere; }
dl.facts .hl { background: #FDE6DD; padding: 1px 7px; border-radius: 4px; font-weight: 500; }
.note { margin-top: 16px; font-size: 15px; color: var(--slate); max-width: 60ch; }

/* toolchain table */
.table-scroll { overflow-x: auto; background: var(--panel); border: 1px solid var(--line); border-radius: 10px; }
table { width: 100%; border-collapse: collapse; min-width: 560px; }
th, td { text-align: left; padding: 13px 20px; border-top: 1px solid var(--line); font-size: 15.5px; }
thead th { border-top: 0; font-size: 14px; color: var(--slate); font-weight: 600; background: #F7F9FA; }
td:first-child { font-weight: 700; }
td:nth-child(2) { color: var(--slate); }
.status { display: inline-flex; align-items: center; gap: 8px; font-weight: 600; font-size: 14.5px; white-space: nowrap; }
.status::before { content: ""; width: 10px; height: 10px; border-radius: 50%; }
.status.live { color: var(--green); }
.status.live::before { background: var(--green); }
.status.cfg { color: var(--ember-ink); }
.status.cfg::before { background: var(--ember); }
.status.next { color: var(--slate); }
.status.next::before { border: 2px solid var(--slate); }

/* code */
.code-head { display: flex; align-items: center; justify-content: space-between; background: #1B2A3A; color: var(--c-text); font-family: var(--mono); font-size: 13px; padding: 10px 16px; border-radius: 10px 10px 0 0; }
.code-head button { font: inherit; color: var(--c-text); background: transparent; border: 1px solid #34506B; border-radius: 6px; padding: 3px 10px; cursor: pointer; }
.code-head button:hover { border-color: var(--c-ember); color: var(--c-ember); }
pre.code { background: var(--console); color: var(--c-text); font-family: var(--mono); font-size: 13.5px; line-height: 1.7; padding: 18px 20px; overflow-x: auto; border-radius: 0 0 10px 10px; }
pre.code .k { color: var(--c-ember); }
pre.code .s { color: var(--c-green); }
pre.code .c { color: var(--c-dim); }

/* roadmap */
.progress-line { display: flex; align-items: center; gap: 16px; margin-bottom: 20px; font-weight: 700; }
.bar { flex: 1; height: 10px; background: var(--line); border-radius: 99px; overflow: hidden; }
.bar span { display: block; height: 100%; width: 0; background: var(--ember); transition: width .3s ease; }
fieldset { background: var(--panel); border: 1px solid var(--line); border-radius: 10px; padding: 8px 20px 12px; margin-bottom: 14px; }
legend { font-weight: 800; font-size: 17px; padding: 0 8px; margin-left: -8px; }
.task { display: flex; gap: 12px; align-items: flex-start; padding: 9px 0; cursor: pointer; }
.task input { margin-top: 6px; width: 18px; height: 18px; accent-color: var(--ember); flex: none; }
.task span { font-size: 16px; }
.task input:checked + span { color: var(--slate); text-decoration: line-through; text-decoration-color: var(--ember); }

/* footer */
footer { border-top: 1px solid var(--line); padding-block: 30px; color: var(--slate); font-size: 15px; }
footer .wrap { display: flex; justify-content: space-between; gap: 12px; flex-wrap: wrap; }
footer code { font-family: var(--mono); font-size: 14px; color: var(--ink); }

/* ---------- responsive ---------- */
@media (max-width: 880px) {
    .hero .wrap, section.block .wrap { grid-template-columns: 1fr; }
    .intro { max-width: 60ch; }
}
@media (max-width: 520px) {
    body { font-size: 16px; }
    dl.facts > div { grid-template-columns: 1fr; gap: 2px; }
    th, td { padding: 11px 14px; }
}
@media (prefers-reduced-motion: reduce) {
    html { scroll-behavior: auto; }
    * { animation: none !important; transition: none !important; }
}
</style>
</head>

<body>

<header class="top">
    <div class="wrap">
        <a class="brand" href="#top" aria-label="MindCircuit DevOps Lab, home">
            <span class="brand-mark" aria-hidden="true">
                <svg viewBox="0 0 24 24" fill="none" stroke="#101820" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 12.5l5 5L20 6"/></svg>
            </span>
            <span>MindCircuit DevOps<small>Batch 18D</small></span>
        </a>
        <nav aria-label="Main">
            <a href="#live">Live status</a>
            <a href="#toolchain">Toolchain</a>
            <a href="#pipeline">Pipeline code</a>
            <a href="#roadmap">Roadmap</a>
        </nav>
    </div>
</header>

<main id="top">

    <!-- HERO -->
    <section class="hero">
        <div class="wrap">
            <div>
                <h1>Ship every commit the way production will.</h1>
                <p class="lede">A hands-on DevOps lab. Push to Git, let Jenkins build the WAR with Maven, and watch it land on Tomcat. This page is the proof.</p>
                <div class="actions">
                    <a class="btn btn-primary" href="#live">See what is running</a>
                    <a class="btn btn-ghost" href="#roadmap">Open the roadmap</a>
                </div>
            </div>

            <div class="console" id="console"
                 data-version="<%= esc(version) %>"
                 data-build="<%= esc(buildLabel) %>"
                 data-commit="<%= esc(commitLabel) %>"
                 data-context="<%= esc(ctx) %>">
                <div class="console-bar">
                    <span>Replay of this repo's Jenkinsfile</span>
                    <button type="button" id="replay">Replay</button>
                </div>
                <p class="stage-group">In the pipeline today</p>
                <ol class="stages" id="stages-live">
                    <li data-state="idle">git checkout</li>
                    <li data-state="idle">Build Artifact</li>
                    <li data-state="idle">Archive</li>
                    <li data-state="idle">deploy</li>
                </ol>
                <p class="stage-group">Next on the roadmap</p>
                <ol class="stages" aria-label="Planned stages">
                    <li class="planned">SonarQube scan</li>
                    <li class="planned">Nexus publish</li>
                    <li class="planned">Docker image</li>
                </ol>
                <div class="log" id="log" aria-label="Simulated pipeline log">
                    <noscript><div class="dim">Turn on JavaScript to replay the pipeline run.</div></noscript>
                </div>
            </div>
        </div>
    </section>

    <!-- LIVE STATUS -->
    <section class="block" id="live">
        <div class="wrap">
            <div>
                <h2>What is running right now</h2>
                <p class="intro">Read straight from the deployed WAR and the Tomcat server that served this request.</p>
            </div>
            <div>
                <dl class="facts">
                    <div><dt>Application version</dt><dd><%= esc(version) %></dd></div>
                    <div><dt>Jenkins build</dt><dd><span class="hl"><%= esc(buildLabel) %></span></dd></div>
                    <div><dt>Git commit</dt><dd><span class="hl"><%= esc(commitLabel) %></span></dd></div>
                    <div><dt>Built at</dt><dd><%= esc(builtAt) %></dd></div>
                    <div><dt>Context path</dt><dd><%= esc(ctx) %></dd></div>
                    <div><dt>Server</dt><dd><%= esc(application.getServerInfo()) %></dd></div>
                    <div><dt>Java runtime</dt><dd><%= esc(System.getProperty("java.version")) %> (<%= esc(System.getProperty("java.vendor")) %>)</dd></div>
                    <div><dt>Host</dt><dd><%= esc(host) %></dd></div>
                    <div><dt>This page served</dt><dd><%= esc(served) %></dd></div>
                </dl>
                <p class="note">Change any line of this page, push to Git, and run the Jenkins job. When the build number and commit above change, your pipeline works end to end.</p>
            </div>
        </div>
    </section>

    <!-- TOOLCHAIN -->
    <section class="block" id="toolchain">
        <div class="wrap">
            <div>
                <h2>The toolchain</h2>
                <p class="intro">What this repo already uses, what is configured but not yet wired in, and what to learn next.</p>
            </div>
            <div class="table-scroll">
                <table>
                    <thead>
                        <tr><th scope="col">Tool</th><th scope="col">Job in the pipeline</th><th scope="col">Status</th></tr>
                    </thead>
                    <tbody>
                        <tr><td>Git and GitHub</td><td>Source of truth for code and the Jenkinsfile</td><td><span class="status live">In the pipeline</span></td></tr>
                        <tr><td>Jenkins</td><td>Runs every stage on each build</td><td><span class="status live">In the pipeline</span></td></tr>
                        <tr><td>Maven</td><td>Compiles and packages the WAR</td><td><span class="status live">In the pipeline</span></td></tr>
                        <tr><td>Tomcat 9</td><td>Hosts the application at /b18app</td><td><span class="status live">In the pipeline</span></td></tr>
                        <tr><td>SonarQube</td><td>Scans code quality and security</td><td><span class="status cfg">Set in pom.xml</span></td></tr>
                        <tr><td>Nexus</td><td>Stores versioned release and snapshot artifacts</td><td><span class="status cfg">Set in pom.xml</span></td></tr>
                        <tr><td>Docker</td><td>Packages the app as a container image</td><td><span class="status cfg">Set in pom.xml</span></td></tr>
                        <tr><td>Kubernetes</td><td>Runs containers with scaling and self-healing</td><td><span class="status next">Up next</span></td></tr>
                        <tr><td>Terraform</td><td>Creates cloud servers from code</td><td><span class="status next">Up next</span></td></tr>
                        <tr><td>Ansible</td><td>Configures servers the same way every time</td><td><span class="status next">Up next</span></td></tr>
                        <tr><td>Prometheus and Grafana</td><td>Metrics and dashboards for what you deployed</td><td><span class="status next">Up next</span></td></tr>
                    </tbody>
                </table>
            </div>
        </div>
    </section>

    <!-- PIPELINE CODE -->
    <section class="block" id="pipeline">
        <div class="wrap">
            <div>
                <h2>Pipeline as code</h2>
                <p class="intro">The whole delivery process lives in one file next to the app, so it is versioned and reviewed like any other change.</p>
            </div>
            <div>
                <div class="code-head">
                    <span>Jenkinsfile (shortened)</span>
                    <button type="button" id="copy">Copy</button>
                </div>
<pre class="code" id="jf"><span class="k">pipeline</span> {
    <span class="k">agent</span> any

    <span class="k">stages</span> {
        <span class="k">stage</span>(<span class="s">'git checkout'</span>) {
            <span class="k">steps</span> { git branch: <span class="s">'main'</span>, url: <span class="s">'https://github.com/YOUR-USER/mindcircuit18d.git'</span> }
        }
        <span class="k">stage</span>(<span class="s">'Build Artifact'</span>) {
            <span class="k">steps</span> { sh <span class="s">'mvn -B clean install -Dbuild.number=$BUILD_NUMBER'</span> }
        }
        <span class="k">stage</span>(<span class="s">'Archive Artifact'</span>) {
            <span class="k">steps</span> { archiveArtifacts artifacts: <span class="s">'target/*.war'</span>, fingerprint: <span class="k">true</span> }
        }
        <span class="k">stage</span>(<span class="s">'deploy'</span>) {
            <span class="k">steps</span> {
                deploy adapters: [tomcat9(credentialsId: <span class="s">'tomcat'</span>, url: <span class="s">'http://TOMCAT-IP:8090/'</span>)],
                       contextPath: <span class="s">'b18app'</span>, war: <span class="s">'**/*.war'</span>
            }
        }
    }
}</pre>
                <p class="note">The full version in the repo adds timeouts, build history limits, workspace cleanup and commented SonarQube and Nexus stages for you to switch on.</p>
            </div>
        </div>
    </section>

    <!-- ROADMAP -->
    <section class="block" id="roadmap">
        <div class="wrap">
            <div>
                <h2>Practice roadmap</h2>
                <p class="intro">Twelve tasks, in the order that builds the most skill. Ticks are saved in this browser.</p>
            </div>
            <div>
                <div class="progress-line">
                    <span id="count">0 of 12 done</span>
                    <div class="bar" role="progressbar" aria-label="Roadmap progress" aria-valuemin="0" aria-valuemax="12" aria-valuenow="0" id="bar"><span id="fill"></span></div>
                </div>

                <fieldset>
                    <legend>Level 1: Trigger and observe</legend>
                    <label class="task"><input type="checkbox" data-id="t1"><span>Add a GitHub webhook so a push starts the Jenkins job</span></label>
                    <label class="task"><input type="checkbox" data-id="t2"><span>Break the build on purpose, read the console log, then fix it</span></label>
                    <label class="task"><input type="checkbox" data-id="t3"><span>Add a post block that reports success or failure</span></label>
                </fieldset>

                <fieldset>
                    <legend>Level 2: Quality and artifacts</legend>
                    <label class="task"><input type="checkbox" data-id="t4"><span>Enable the SonarQube scan stage and read the report</span></label>
                    <label class="task"><input type="checkbox" data-id="t5"><span>Fail the build when the quality gate fails</span></label>
                    <label class="task"><input type="checkbox" data-id="t6"><span>Publish the WAR to Nexus with mvn deploy</span></label>
                </fieldset>

                <fieldset>
                    <legend>Level 3: Containers</legend>
                    <label class="task"><input type="checkbox" data-id="t7"><span>Write a Dockerfile that runs this WAR on Tomcat</span></label>
                    <label class="task"><input type="checkbox" data-id="t8"><span>Push the image to a registry and run it from Jenkins</span></label>
                </fieldset>

                <fieldset>
                    <legend>Level 4: Infrastructure as code</legend>
                    <label class="task"><input type="checkbox" data-id="t9"><span>Create the EC2 server with Terraform</span></label>
                    <label class="task"><input type="checkbox" data-id="t10"><span>Install and configure Tomcat with an Ansible playbook</span></label>
                </fieldset>

                <fieldset>
                    <legend>Level 5: Operate it</legend>
                    <label class="task"><input type="checkbox" data-id="t11"><span>Add Prometheus and Grafana and chart request counts</span></label>
                    <label class="task"><input type="checkbox" data-id="t12"><span>Roll back to the previous build number from Jenkins</span></label>
                </fieldset>
            </div>
        </div>
    </section>

</main>

<footer>
    <div class="wrap">
        <span>MindCircuit DevOps Lab, Batch 18D. Built by Jenkins, served by Tomcat.</span>
        <span>Version <code><%= esc(version) %></code> from build <code><%= esc(buildLabel) %></code></span>
    </div>
</footer>

<script>
(function () {
    var reduce = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

    /* ----- pipeline replay ----- */
    var con = document.getElementById('console');
    var log = document.getElementById('log');
    var chips = document.querySelectorAll('#stages-live li');
    var timers = [];

    function line(parts) {
        var row = document.createElement('div');
        parts.forEach(function (p) {
            var s = document.createElement('span');
            s.textContent = p[0];
            if (p[1]) s.className = p[1];
            row.appendChild(s);
        });
        log.appendChild(row);
    }
    function setStage(i, state) { chips[i].setAttribute('data-state', state); }

    function plan() {
        var v = con.getAttribute('data-version');
        var b = con.getAttribute('data-build');
        var c = con.getAttribute('data-commit');
        var p = con.getAttribute('data-context');
        return [
            [0,    function () { line([['Started by GitHub push to main', 'dim']]); }],
            [300,  function () { setStage(0, 'running'); line([['[git checkout] ', 'tag'], ['Cloning branch main']]); }],
            [900,  function () { line([['Checked out commit ' + c, 'dim']]); }],
            [1300, function () { setStage(0, 'pass'); setStage(1, 'running'); line([['[Build Artifact] ', 'tag'], ['mvn -B clean install']]); }],
            [2000, function () { line([['[INFO] Building war: devops-' + v + '.war', 'dim']]); }],
            [2700, function () { line([['[INFO] BUILD SUCCESS', 'ok']]); }],
            [3000, function () { setStage(1, 'pass'); setStage(2, 'running'); line([['[Archive] ', 'tag'], ['Fingerprinting target/devops-' + v + '.war']]); }],
            [3700, function () { setStage(2, 'pass'); setStage(3, 'running'); line([['[deploy] ', 'tag'], ['Deploying to Tomcat 9 at ' + p]]); }],
            [4800, function () { line([['Deployment finished', 'dim']]); }],
            [5100, function () { setStage(3, 'pass'); line([['Finished: SUCCESS (' + b + ')', 'ok']]); }]
        ];
    }

    function run() {
        timers.forEach(clearTimeout);
        timers = [];
        log.textContent = '';
        chips.forEach(function (c, i) { setStage(i, 'idle'); });
        plan().forEach(function (step) {
            if (reduce) { step[1](); } else { timers.push(setTimeout(step[1], step[0])); }
        });
    }
    document.getElementById('replay').addEventListener('click', run);
    run();

    /* ----- copy Jenkinsfile ----- */
    var copyBtn = document.getElementById('copy');
    copyBtn.addEventListener('click', function () {
        var text = document.getElementById('jf').innerText;
        function done(ok) {
            copyBtn.textContent = ok ? 'Copied' : 'Select and copy manually';
            setTimeout(function () { copyBtn.textContent = 'Copy'; }, 1800);
        }
        try {
            navigator.clipboard.writeText(text).then(function () { done(true); }, function () { done(false); });
        } catch (e) { done(false); }
    });

    /* ----- roadmap progress ----- */
    var KEY = 'mc-devops-roadmap-v1';
    var boxes = document.querySelectorAll('.task input');
    var saved = [];
    try { saved = JSON.parse(localStorage.getItem(KEY) || '[]'); } catch (e) { saved = []; }

    function render() {
        var n = 0, ids = [];
        boxes.forEach(function (b) { if (b.checked) { n++; ids.push(b.getAttribute('data-id')); } });
        document.getElementById('count').textContent = n + ' of ' + boxes.length + ' done';
        document.getElementById('fill').style.width = (n / boxes.length * 100) + '%';
        document.getElementById('bar').setAttribute('aria-valuenow', n);
        try { localStorage.setItem(KEY, JSON.stringify(ids)); } catch (e) { /* storage unavailable */ }
    }
    boxes.forEach(function (b) {
        b.checked = saved.indexOf(b.getAttribute('data-id')) !== -1;
        b.addEventListener('change', render);
    });
    render();
})();
</script>

</body>
</html>
