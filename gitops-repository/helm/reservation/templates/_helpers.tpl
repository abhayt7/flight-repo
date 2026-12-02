{{- define "flight-reservation.name" -}}
reservation
{{- end -}}
{{- define "flight-reservation.labels" -}}
app.kubernetes.io/name: reservation
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version | replace "+" "_" }}
{{- end -}}
