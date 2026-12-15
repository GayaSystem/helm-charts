{{- define "application-tmpl.hostname" -}}
{{- if and (eq .Values.env "prod") .Values.ingress.hostname -}}
{{- .Values.ingress.hostname -}}
{{- end -}}
{{- end -}}
{{- define "application-tmpl.middleware.chain" -}}
{{ include "common.names.fullname" . }}-chain
{{- end -}}
{{- define "application-tmpl.middleware.redirect" -}}
{{ include "common.names.fullname" . }}-redirect-slash
{{- end -}}
{{- define "application-tmpl.middleware.replace" -}}
{{ include "common.names.fullname" . }}-replace-path
{{- end -}}