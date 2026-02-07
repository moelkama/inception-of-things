#!/bin/bash

step () {
  title="$1"
  shift

  echo $'\n\033[1;32m▶ '"$title"$'\033[0m'
}

NAMESPACE="gitlab"
PROJECT_NAME="akatfi"
GITHUB_URL="https://github.com/moelkama/akatfi.git"

step "Starting GitLab Initialization ..."

step "Finding Toolbox pod in namespace: $NAMESPACE..."
TOOLBOX_POD=$(kubectl get pods -n $NAMESPACE -l app=toolbox -o jsonpath='{.items[0].metadata.name}')

if [ -z "$TOOLBOX_POD" ]; then
    echo "❌ Error: Could not find toolbox pod. Is GitLab installed in '$NAMESPACE'?"
    exit 1
fi

step "✅ Found Pod: $TOOLBOX_POD"

step "importing..."
IMPORT_CMD="
u = User.find_by_username('root')
path = '$PROJECT_NAME'
project = Project.find_by_full_path(\"#{u.username}/#{path}\")

if project
  puts 'SUCCESS: Already exists'
  exit 0
else
  params = {
    name: path,
    path: path,
    namespace_id: u.namespace.id,
    import_url: '$GITHUB_URL',
    visibility_level: 20
  }
  p = Projects::CreateService.new(u, params).execute
  puts p.persisted? ? 'SUCCESS: Created' : 'FAILED: ' + p.errors.full_messages.to_s
end"

RESULT=$(kubectl exec -n $NAMESPACE $TOOLBOX_POD -- gitlab-rails runner "$IMPORT_CMD")

if [[ $RESULT == *"SUCCESS"* ]]; then
    step "Import request accepted!"
else
    echo -e "\033[1;31m❌ Import failed: $RESULT\033[0m"
    exit 1
fi

step "Waiting for import to finish..."
while true; do
    STATUS=$(kubectl exec -n $NAMESPACE $TOOLBOX_POD -- gitlab-rails runner "puts Project.find_by_path('$PROJECT_NAME')&.import_status")
    
    if [ "$STATUS" == "finished" ]; then
        echo "🎉 Success! Repo is ready."
        break
    elif [ "$STATUS" == "failed" ]; then
        echo "❌ Repo import failed in GitLab."
        exit 1
    else
        echo "Status: $STATUS... (checking again in 10s)"
        sleep 10
    fi
done

step "GitLab Initialization Complete Successfully! Repo '$PROJECT_NAME' is ready in namespace '$NAMESPACE'."