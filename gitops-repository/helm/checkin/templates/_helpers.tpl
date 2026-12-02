{{- define "flight-checkin.name" -}}
checkin
{{- end -}}
{{- define "flight-checkin.labels" -}}
app.kubernetes.io/name: checkin
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version | replace "+" "_" }}
{{- end -}}
