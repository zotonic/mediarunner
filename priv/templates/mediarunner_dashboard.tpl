{% extends "admin_base.tpl" %}

{% block title %}{_ Media runner _}{% endblock %}

{% block bodyclass %}mediarunner{% endblock %}

{% block head_extra %}{% lib "css/mediarunner.css" %}{% endblock %}

{% block navigation %}
<nav class="mr-nav" aria-label="{_ Main navigation _}">
    <a href="{% url home %}" class="mr-brand"><span aria-hidden="true">▧</span> {_ Media runner _}</a>
    {% if m.acl.is_admin %}<a href="{% url mediarunner_consumers %}">{_ Consumers _}</a>{% endif %}
    <a href="{% url admin_oauth2_apps %}">{_ OAuth2 clients _}</a>
    <a href="{% url admin %}">{_ Site administration _}</a>
    <a href="{% url logoff %}">{_ Log out _}</a>
</nav>
{% endblock %}

{% block content %}
<main id="mediarunner" class="mr-dashboard">
    {% if m.acl.user %}
        {% with m.mediarunner.sandbox as sandbox %}
            {% if sandbox %}
                <section id="mr-isolation-alarm" class="mr-isolation-alarm" role="alert" aria-atomic="true" aria-labelledby="mr-isolation-title"{% if sandbox.state != 'unsupported' and sandbox.state != 'error' %} hidden{% endif %}>
                    <span class="mr-isolation-icon" aria-hidden="true">⚠</span>
                    <div>
                        <h2 id="mr-isolation-title">{_ Sandbox isolation unavailable _}</h2>
                        <p id="mr-isolation-message">{{ sandbox.message|escape }}</p>
                    </div>
                </section>
            {% endif %}
        {% endwith %}
    {% endif %}
    <header class="mr-heading">
        <div><p class="mr-eyebrow">{_ PROCESSING OPERATIONS _}</p><h1>{_ Queue overview _}</h1>
            <p>{_ Media processing and result delivery _}</p></div>
        <div class="mr-refresh"><p id="mr-freshness" role="status" aria-live="polite">{_ Connecting… _}</p>
            <button id="mr-refresh" type="button">{_ Refresh now _}</button>
            <label><input id="mr-live" type="checkbox" checked> {_ Auto-refresh every 10 seconds _}</label></div>
    </header>
    {% if m.acl.user %}
        {% with m.mediarunner.sandbox as sandbox %}
            {% if sandbox %}
                <section class="mr-tools" aria-label="{_ Processing tools _}">
                    <div class="mr-tools-list">
                        {% include "_mediarunner_tool_status.tpl" name="ImageMagick" tool=sandbox.imagemagick description=_"Image conversion and previews" %}
                        {% include "_mediarunner_tool_status.tpl" name="FFmpeg" tool=sandbox.ffmpeg description=_"Audio and video processing" %}
                        {% include "_mediarunner_tool_status.tpl" name="ExifTool" tool=sandbox.exiftool description=_"PDF metadata" %}
                        {% include "_mediarunner_tool_status.tpl" name="Xberg" tool=sandbox.xberg description=_"PDF and Office text" %}
                    </div>
                    <div class="mr-tools-footer">
                        <p>{_ Image metadata stripping _}: <strong>{% if sandbox.exiftool.strip_formats %}JPEG, PNG, GIF{% else %}{_ Unavailable _}{% endif %}</strong> <span class="mr-tools-note">· {_ No PDF stripping _}</span></p>
                        <p id="mr-sandbox" class="mr-tool-isolation" role="status" aria-live="polite" data-state="{{ sandbox.state|escape }}"{% if sandbox.state == 'unsupported' or sandbox.state == 'error' %} hidden{% endif %}>{{ sandbox.message|escape }}</p>
                    </div>
                </section>
            {% endif %}
        {% endwith %}
    {% endif %}
    <p id="mr-error" class="mr-alert" role="alert" hidden>{_ Updates are unavailable. Last received data remains visible. _}</p>
    <section class="mr-metrics" aria-label="{_ Queue status _}">
        <article><h2>{_ Waiting _}</h2><strong id="mr-queued">—</strong><p>{_ Jobs ready to process _}</p></article>
        <article><h2>{_ Running _}</h2><strong id="mr-running">—</strong><p><span id="mr-workers">—</span> {_ general workers _} · <span id="mr-ffmpeg-workers">—</span> {_ ffmpeg render workers _}</p></article>
        <article><h2>{_ Completed _}</h2><strong id="mr-completed">—</strong><p>{_ In the last 24 hours _}</p></article>
        <article><h2>{_ Needs attention _}</h2><strong id="mr-attention">—</strong><p>{_ Processing or delivery failures, last 24 hours _}</p></article>
    </section>
    <div class="mr-charts">
        <section class="mr-panel mr-throughput"><div class="mr-panel-heading"><h2>{_ Processing throughput _}</h2><span>{_ Last 24 hours · jobs per hour _}</span></div>
            <h3>{_ Completed jobs per hour (UTC) _}</h3>
            <div id="mr-throughput-completed" class="mr-throughput-chart"></div>
            <h3>{_ Failed jobs per hour (UTC) _}</h3>
            <div id="mr-throughput-failed" class="mr-throughput-chart"></div>
            <details><summary>{_ View chart data _}</summary><div class="mr-table-scroll"><table id="mr-chart-table"><thead><tr><th>{_ Hour (UTC) _}</th><th>{_ Completed _}</th><th>{_ Failed _}</th></tr></thead><tbody id="mr-chart-data"></tbody></table></div></details>
        </section>
        <section class="mr-panel"><h2>{_ Result delivery _}</h2><p>{_ Pending callbacks and outcomes from the last 24 hours _}</p>
            <div id="mr-delivery" class="mr-delivery"></div>
            <p class="mr-note">{_ Failed callbacks retry automatically until the job deadline or retry limit. _}</p>
        </section>
    </div>
    <section class="mr-panel mr-cache-panel" aria-label="{_ Media cache _}">
        <div><h2>{_ Media cache _}</h2><p>{_ Sources and successful results · least recently used entries are evicted first _}</p></div>
        <div><strong id="mr-cache-size">—</strong><p><span id="mr-cache-items">—</span> {_ cached items _}</p></div>
        <meter id="mr-cache-meter" min="0" max="1" value="0" aria-label="{_ Cache capacity used _}"></meter>
    </section>
    <section class="mr-panel mr-jobs">
        <div class="mr-panel-heading"><div><h2>{_ Jobs _}</h2><p>{_ Up to 100 jobs · active jobs first · history retained for 7 days _}</p></div>
            <label>{_ Show _} <select id="mr-filter">
                <option value="">{_ All jobs _}</option><option value="queued">{_ Waiting _}</option>
                <option value="running">{_ Running _}</option><option value="completed">{_ Completed _}</option>
                <option value="failed">{_ Processing or delivery failed _}</option><option value="pending">{_ Callback pending _}</option>
            </select></label></div>
        <div class="mr-table-scroll"><table><thead><tr><th>{_ Job _}</th><th>{_ Processor _}</th><th>{_ Status _}</th><th>{_ Created _}</th><th>{_ Duration _}</th><th>{_ Delivery _}</th><th>{_ Attempts _}</th></tr></thead><tbody id="mr-jobs"></tbody></table></div>
        <p id="mr-empty" hidden>{_ No jobs match this view. _}</p>
    </section>
    <div id="mr-labels" hidden>
        <span data-key="starting">{_ Waiting for capacity _}</span>
        <span data-key="queued">{_ Waiting _}</span><span data-key="running">{_ Running _}</span>
        <span data-key="completed">{_ Completed _}</span><span data-key="failed">{_ Failed _}</span>
        <span data-key="pending">{_ Pending _}</span><span data-key="sending">{_ Sending _}</span>
        <span data-key="waiting">{_ Awaiting processing _}</span><span data-key="delivered">{_ Delivered _}</span>
        <span data-key="expired">{_ Expired _}</span><span data-key="updated">{_ Updated _}</span>
        <span data-key="cached">{_ Cached result _}</span>
        <span data-key="paused">{_ Auto-refresh paused _}</span>
    </div>
</main>
{% endblock %}

{% block js_extra %}{% lib "js/mediarunner.js" %}{% endblock %}
