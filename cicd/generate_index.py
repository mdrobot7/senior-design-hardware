import os
import subprocess

refs = [d for d in os.listdir('Outputs') if d != 'index.html' and d != 'models']

def get_date_for_ref(ref):
  subprocess.call(['git', 'fetch', 'origin', ref], encoding='ascii')
  try:
    return subprocess.check_output(['git', 'show', '--no-patch', "--date=format:%Y-%m-%d %H:%M:%S", '--format=%cd', ref, '--'], encoding='ascii').strip()
  except:
    return subprocess.check_output(['git', 'show', '--no-patch', "--date=format:%Y-%m-%d %H:%M:%S", '--format=%cd', f'origin/{ref}', '--'], encoding='ascii').strip()


refs_date_map = {ref: get_date_for_ref(ref) for ref in refs}

refs.sort(key=lambda r: refs_date_map[r], reverse=True)

def create_files_list(ref, project, commit_hash):
  print(f"Indexing project {project} @ {ref}/{commit_hash}")
  commit_dir = os.path.join(ref, commit_hash, project)

  files = os.listdir(os.path.join('Outputs', commit_dir))
  files.sort()

  # Make readme come first and hash come last
  files.insert(0, files.pop(files.index('README.md')))
  files.append(files.pop(files.index('project_hash')))

  def extra(file):
    if file.endswith('.wrl'):
      return f'&nbsp;&nbsp;<a class="model-view" href="{os.path.join(commit_dir, file)}">3D Viewer</a>'
    return ''

  return '\n'.join(f'<li><a href="{os.path.join(commit_dir, file)}">{file}</a>{extra(file)}</li>' for file in files)

def create_ref_block(ref, project):
  commit_hash = os.listdir(os.path.join('Outputs', ref))[0]

  return f"""\
<b>{ref} ({commit_hash[:8]} @ {refs_date_map[ref]})</b><br>
<ul style="left:1em;position:relative;">
{create_files_list(ref, project, commit_hash)}
</ul>"""

project_refs_map = {}
for ref in refs:
  projects = os.listdir(os.path.join('Outputs', ref, os.listdir(os.path.join('Outputs', ref))[0]))
  for project in projects:
    if project not in project_refs_map:
      project_refs_map[project] = []
    project_refs_map[project].append(ref)

def create_project_block(project):
  ref_str = '<hr>'.join(create_ref_block(ref, project) for ref in project_refs_map[project])
  return f"""\
<h2>{project}</h2>
<div style="left:2em;position:relative">
{ref_str}
</div>"""

project_str = '<hr>'.join(create_project_block(project) for project in sorted(project_refs_map.keys()))

out = f"""\
<!DOCTYPE html>
<html>
  <head>
    <title>ISU Chip Fab Hardware Outputs</title>
  </head>
  <body>
  	<h1>ISU Chip Fab Hardware Outputs</h1>
    <hr>
  	{project_str}
    <script>
      document.querySelectorAll('.model-view').forEach(a => a.href='https://3dviewer.net/index.html#model=' + a.href)
    </script>
  </body>
</html>"""

with open('Outputs/index.html', 'w+') as file:
  file.write(out)