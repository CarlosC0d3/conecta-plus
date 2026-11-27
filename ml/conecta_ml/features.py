"""Same text transformations for fitting and inference; no IDs as features."""
import re
import unicodedata
import numpy as np
from sklearn.feature_extraction.text import TfidfVectorizer

FIELDS = ('skillsOffered', 'needs', 'interests', 'experiences')
FEATURE_NAMES = ('offer_to_need', 'need_to_offer', 'shared_interests',
                 'shared_skills', 'shared_needs', 'whole_profile', 'reciprocity',
                 'goal_complement', 'requester_missing', 'candidate_missing',
                 'experience_to_need', 'need_to_experience')

def normalize(text):
    text = unicodedata.normalize('NFKD', text or '')
    return re.sub(r'\s+', ' ', ''.join(c for c in text if not unicodedata.combining(c)).lower()).strip()

def field(profile, key):
    return normalize(' '.join(profile.get(key) or []))

def document(profile):
    return ' '.join(field(profile, k) for k in FIELDS).strip()

class PairFeatures:
    def __init__(self):
        self.vectorizer = TfidfVectorizer(analyzer='char_wb', ngram_range=(3, 5),
                                        max_features=12000, sublinear_tf=True)

    def fit(self, profiles):
        docs = [document(p) for p in profiles]
        if not any(docs):
            raise ValueError('No usable training text')
        self.vectorizer.fit(docs)
        return self

    def transform(self, pairs):
        if not pairs:
            return np.empty((0, len(FEATURE_NAMES)))
        left, right = zip(*pairs)
        la = {k:self.vectorizer.transform([field(p,k) for p in left]) for k in FIELDS}
        rb = {k:self.vectorizer.transform([field(p,k) for p in right]) for k in FIELDS}
        def cos(a,b):return np.asarray(a.multiply(b).sum(axis=1)).ravel()
        offer = cos(la['skillsOffered'], rb['needs'])
        need = cos(la['needs'], rb['skillsOffered'])
        whole = cos(self.vectorizer.transform([document(p) for p in left]),
                    self.vectorizer.transform([document(p) for p in right]))
        goals = [float((a.get('connectionGoal') in ('TEACH','BOTH') and b.get('connectionGoal') in ('LEARN','BOTH')) or
                       (b.get('connectionGoal') in ('TEACH','BOTH') and a.get('connectionGoal') in ('LEARN','BOTH')))
                 for a,b in pairs]
        missing = lambda ps:[sum(not field(p,k) for k in FIELDS)/len(FIELDS) for p in ps]
        return np.column_stack([offer, need, cos(la['interests'],rb['interests']),
            cos(la['skillsOffered'],rb['skillsOffered']),cos(la['needs'],rb['needs']),whole,
            offer*need,goals,missing(left),missing(right),cos(la['experiences'],rb['needs']),cos(la['needs'],rb['experiences'])])

def explain(a,b):
    """Grounded description, not a causal explanation of the estimator."""
    def common(xs,ys):
        wanted = {normalize(y) for y in ys}
        return next((x for x in xs if normalize(x) in wanted), None)
    term = common(a.get('needs',[]),b.get('skillsOffered',[]))
    if term:return 'Você deseja aprender e esta pessoa oferece: '+term[:140]+'.'
    term = common(a.get('skillsOffered',[]),b.get('needs',[]))
    if term:return 'Você oferece e esta pessoa deseja aprender: '+term[:140]+'.'
    term = common(a.get('needs',[]),b.get('experiences',[]))
    if term:return 'Esta pessoa informou experiência no que você deseja aprender: '+term[:130]+'.'
    term = common(a.get('interests',[]),b.get('interests',[]))
    if term:return 'Interesse informado em comum: '+term[:140]+'.'
    return 'Ordenação experimental pelos saberes, necessidades e interesses informados; confira o perfil antes de conectar.'
