#!/bin/sh
# Finds all edited files with extension '.rb' and runs RSpec on them
echo 'git diff --name-only --cached | grep -e "^spec/\(requests\|models\|lib\|decorators\|form\|mailers\|jobs\|policies\|serializers\|services\|interactors\).*.rb"  | xargs -I_file -- sh -c "bundle exec rspec --format documentation _file"'
git diff --name-only --cached | 
grep -e "^spec/\(requests\|models\|lib\|decorators\|form\|mailers\|jobs\|policies\|serializers\|services\|interactors\).*.rb" |
xargs -I_file -- sh -c "bundle exec rspec --format documentation _file"
