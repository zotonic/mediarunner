<div class="mr-tool">
    <div class="mr-tool-info">
        <strong>{{ name|escape }}</strong>
        {% if tool.version %}<span class="mr-tool-version" title="{{ tool.version|escape }}">{{ tool.version|escape }}</span>{% endif %}
        <span class="mr-tool-purpose">{{ description|escape }}</span>
    </div>
    <span class="mr-tool-state" data-available="{% if tool.available %}true{% else %}false{% endif %}">
        <span aria-hidden="true">{% if tool.available %}●{% else %}○{% endif %}</span>
        {% if tool.available %}{_ Available _}{% else %}{_ Unavailable _}{% endif %}
    </span>
</div>
