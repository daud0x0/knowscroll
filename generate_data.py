import urllib.request
import json
import random
import html
import concurrent.futures

def fetch_quizzes():
    quizzes = []
    print("Fetching Quizzes...")
    for _ in range(4): # Fetch enough to get 100 unique
        try:
            req = urllib.request.Request("https://opentdb.com/api.php?amount=50&type=multiple")
            res = urllib.request.urlopen(req)
            data = json.loads(res.read())
            quizzes.extend(data.get("results", []))
            import time
            time.sleep(5.5)
        except Exception as e:
            print("Quiz fetch error:", e)
    
    # Deduplicate
    unique_q = {}
    for q in quizzes:
        unique_q[q['question']] = q
    
    final_quizzes = list(unique_q.values())[:100]
    return final_quizzes

def fetch_words():
    print("Fetching Words...")
    words = []
    topics = ["science", "philosophy", "history", "art", "technology", "nature", "space", "weather"]
    
    for topic in topics:
        try:
            url = f"https://api.datamuse.com/words?ml={topic}&md=d&max=50"
            req = urllib.request.Request(url)
            res = urllib.request.urlopen(req)
            data = json.loads(res.read())
            
            for item in data:
                if "defs" in item and len(item["defs"]) > 0:
                    word = item["word"]
                    definition = item["defs"][0].split("\t")[-1]
                    words.append({
                        "word": word,
                        "definition": definition,
                        "example": f"A common example of {word}."
                    })
        except Exception as e:
            print("Word fetch error:", e)
            
    # Deduplicate
    unique_w = {}
    for w in words:
        if w["word"] not in unique_w:
            unique_w[w["word"]] = w
            
    final_words = list(unique_w.values())[:100]
    return final_words

def fetch_single_fact(_):
    try:
        req = urllib.request.Request("https://uselessfacts.jsph.pl/api/v2/facts/random")
        res = urllib.request.urlopen(req)
        return json.loads(res.read())["text"]
    except:
        return None

def fetch_facts():
    print("Fetching Facts...")
    facts = []
    # Use thread pool to fetch 120 facts rapidly
    with concurrent.futures.ThreadPoolExecutor(max_workers=10) as executor:
        results = executor.map(fetch_single_fact, range(120))
        for res in results:
            if res and res not in facts:
                facts.append(res)
    
    # Also grab some dog facts to ensure we hit 100
    try:
        req = urllib.request.Request("https://dog-api.kinduff.com/api/facts?number=100")
        res = urllib.request.urlopen(req)
        dog_facts = json.loads(res.read())["facts"]
        facts.extend(dog_facts)
    except:
        pass

    unique_f = list(set(facts))[:100]
    return unique_f

def main():
    quizzes = fetch_quizzes()
    words = fetch_words()
    facts = fetch_facts()
    
    with open("lib/data/repositories/mock_knowledge_data.dart", "w", encoding="utf-8") as f:
        f.write("import '../../domain/entities/card.dart';\n\n")
        f.write("final List<KnowledgeCard> generatedCardsData = [\n")
        
        card_id = 1
        
        # Write 100 Words
        for w in words:
            word_str = w['word'].capitalize().replace("'", "\\'")
            def_str = w['definition'].capitalize().replace("'", "\\'")
            ex_str = w['example'].replace("'", "\\'")
            f.write(f"  WordCard(id: 'w{card_id}', category: 'Vocabulary', word: '{word_str}', definition: '{def_str}', example: '{ex_str}'),\n")
            card_id += 1
            
        # Write 100 Facts
        for fact in facts:
            fact_str = fact.replace("'", "\\'").replace('\n', ' ')
            f.write(f"  FactCard(id: 'f{card_id}', category: 'Fact', fact: '{fact_str}', explanation: 'Interesting truth!', source: 'API'),\n")
            card_id += 1
            
        # Write 100 Quizzes
        for q in quizzes:
            question = html.unescape(q['question']).replace("'", "\\'").replace('\n', ' ')
            correct = html.unescape(q['correct_answer']).replace("'", "\\'")
            options = [html.unescape(o).replace("'", "\\'") for o in q['incorrect_answers']]
            options.append(correct)
            random.shuffle(options)
            correct_idx = options.index(correct)
            category = html.unescape(q['category']).replace("'", "\\'")
            
            opts_str = ", ".join([f"'{o}'" for o in options])
            f.write(f"  QuizCard(id: 'q{card_id}', category: '{category}', question: '{question}', options: [{opts_str}], correctOptionIndex: {correct_idx}, explanation: 'The correct answer is {correct}.'),\n")
            card_id += 1
            
        f.write("];\n")
        
    print(f"Generated {len(words)} words, {len(facts)} facts, and {len(quizzes)} quizzes.")

if __name__ == '__main__':
    main()
