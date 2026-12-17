import argparse, json
from pathlib import Path
import firebase_admin
from firebase_admin import credentials, firestore
p=argparse.ArgumentParser(); p.add_argument('--project',required=True); p.add_argument('--key',required=True); a=p.parse_args()
key=json.loads(Path(a.key).read_text()); assert key['project_id']==a.project, 'Project ID mismatch'
firebase_admin.initialize_app(credentials.Certificate(a.key), {'projectId':a.project})
db=firestore.client(); data=json.loads(Path(__file__).with_name('catalog.json').read_text()); batch=db.batch()
for collection,docs in data.items():
 for doc,fields in docs.items(): batch.set(db.collection(collection).document(doc),fields,merge=True)
batch.commit(); print('Seeded',sum(map(len,data.values())),'documents in',a.project)
