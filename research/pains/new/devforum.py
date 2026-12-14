# One row per DevForum topic fetched by devforum.sh, most liked first: id, category, likes, views, created, title.
import glob, json, os, sys
CATS = {23: 'engine-features', 24: 'studio-features', 55: 'scripting-support', 28: 'engine-bugs'}
topics = {}
for f in glob.glob(os.path.join(sys.argv[1], '*.json')):
    try: d = json.load(open(f))
    except ValueError: continue
    for t in d.get('topic_list', {}).get('topics', []):
        topics.setdefault(t['id'], t)
print('id\tcategory\tlikes\tviews\tcreated\ttitle')
for t in sorted(topics.values(), key=lambda t: (-t.get('like_count', 0), t['id'])):
    title = ' '.join(t['title'].split()).replace('\t', ' ')
    print(f"{t['id']}\t{CATS.get(t.get('category_id'), t.get('category_id'))}\t{t.get('like_count', 0)}\t{t.get('views', 0)}\t{t['created_at'][:10]}\t{title}")
