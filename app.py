import streamlit as st
import mysql.connector
import pandas as pd
from contextlib import contextmanager

# ==============================================================================
# 1. PAGE CONFIGURATION & THEME
# ==============================================================================
st.set_page_config(
    page_title="Hogwarts Unlocked",
    page_icon="🪄",
    layout="wide",
    initial_sidebar_state="expanded"
)

def load_css():
    st.markdown("""
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Cinzel:wght@400;700&family=Lora:ital,wght@0,400;0,600;1,400&display=swap');
        html, body, [class*="st-"] { font-family: 'Lora', serif; }
        .stApp {
            background-image: url("https://images.unsplash.com/photo-1551269901-5c5e14c25df7?q=80&w=2070&auto=format&fit=crop");
            background-size: cover; background-repeat: no-repeat; background-attachment: fixed;
        }
        .main .block-container {
            background-color: rgba(11, 16, 32, 0.85); backdrop-filter: blur(10px);
            border-radius: 20px; padding: 2rem; box-shadow: 0 8px 32px 0 rgba(0, 0, 0, 0.37);
            border: 1px solid rgba(255, 255, 255, 0.18);
        }
        .st-emotion-cache-16txtl3 { background-color: rgba(11, 16, 32, 0.95); border-right: 1px solid rgba(255, 255, 255, 0.18); }
        h1, h2, h3 { font-family: 'Cinzel', serif; font-weight: 700; color: #EAE3D3; text-shadow: 2px 2px 4px rgba(0,0,0,0.5); }
        .kpi-card { background: rgba(31, 41, 55, 0.5); border: 1px solid #4B5563; border-radius: 16px; padding: 20px; text-align: center; transition: all 0.3s ease; }
        .kpi-card:hover { box-shadow: 0 0 15px rgba(234, 227, 211, 0.5); transform: translateY(-5px); }
        .kpi-val { font-size: 36px; font-weight: 800; line-height: 1; color: #FFFFFF; }
        .kpi-label { font-size: 14px; color: #D1D5DB; margin-top: 8px; }
        .house-Gryffindor { background:#AE0001; } .house-Slytherin { background:#2A623D; }
        .house-Ravenclaw { background:#0E1A40; } .house-Hufflepuff { background:#C39400; color: #000; }
        .badge { display:inline-block; padding: 4px 10px; border-radius:12px; font-size:12px; font-weight:600; color:white; }
        .badge-neutral { background:#6b7280; }
    </style>
    """, unsafe_allow_html=True)

load_css()

# ==============================================================================
# 2. DATABASE CONNECTION
# ==============================================================================
@st.cache_resource(show_spinner="Connecting to the Room of Requirement...")
def get_connection():
    return mysql.connector.connect(
        host="localhost",
        user="root",
        password="YOUR_MYSQL_PASSWORD",  # IMPORTANT: Replace with your local MySQL password to run the app
        database="hogwarts_unlocked",
        autocommit=True,
    )

@contextmanager
def db_cursor(dict_cursor: bool = True):
    conn = get_connection()
    try:
        cursor = conn.cursor(dictionary=dict_cursor)
        yield cursor
    finally:
        if 'cursor' in locals() and cursor:
            cursor.close()

@st.cache_data(show_spinner="Casting a spell to fetch data...")
def read_sql(query: str, params: tuple | None = None) -> pd.DataFrame:
    with db_cursor(True) as cur:
        cur.execute(query, params or ())
        rows = cur.fetchall()
    return pd.DataFrame(rows)

# ==============================================================================
# 3. COMPLETE QUERY LIBRARY
# ==============================================================================

QUERIES = {
    # === Character Insights ===
    "Top 10 Most Active Characters (by event participation)": """
        SELECT c.full_name AS 'Character', COUNT(ep.event_id) AS 'Events Attended'
        FROM event_participation ep JOIN characters c ON ep.character_id = c.character_id
        GROUP BY c.character_id ORDER BY `Events Attended` DESC LIMIT 10;
    """,
    "Characters with highest spell usage count": """
        SELECT c.full_name, COUNT(*) AS spell_count
        FROM spell_usage su
        JOIN characters c ON su.character_id = c.character_id
        GROUP BY c.character_id
        ORDER BY spell_count DESC
        LIMIT 10;
    """,
    "Characters with the most diverse spell usage": """
        SELECT c.full_name AS 'Character', COUNT(DISTINCT su.spell_id) AS 'Distinct Spells Cast'
        FROM spell_usage su JOIN characters c ON su.character_id = c.character_id
        GROUP BY c.character_id ORDER BY `Distinct Spells Cast` DESC LIMIT 10;
    """,
    "Character's Last Known Event Before Death": """
        WITH CharacterEventRank AS (
            SELECT ep.character_id, e.name AS event_name,
                   ROW_NUMBER() OVER(PARTITION BY ep.character_id ORDER BY e.event_date DESC) as event_rank
            FROM event_participation ep JOIN events e ON ep.event_id = e.event_id
        )
        SELECT c.full_name AS 'Character', cer.event_name AS 'Last Event'
        FROM characters c JOIN CharacterEventRank cer ON c.character_id = cer.character_id
        WHERE c.death_year IS NOT NULL AND cer.event_rank = 1 ORDER BY c.full_name;
    """,
    "Character's Signature Spell (Most Used)": """
        WITH CharacterSpellRank AS (
            SELECT c.full_name, s.spell_name, SUM(su.usage_count) AS total_uses,
                   ROW_NUMBER() OVER(PARTITION BY c.full_name ORDER BY SUM(su.usage_count) DESC) as spell_rank
            FROM spell_usage su
            JOIN characters c ON su.character_id = c.character_id
            JOIN spells s ON su.spell_id = s.spell_id
            GROUP BY c.full_name, s.spell_name
        )
        SELECT full_name AS 'Character', spell_name AS 'Signature Spell', total_uses AS 'Times Used'
        FROM CharacterSpellRank WHERE spell_rank = 1 ORDER BY `Times Used` DESC;
    """,
    "Character's First Spell Ever Cast": """
        WITH FirstSpellRank AS (
            SELECT su.character_id, s.spell_name, e.name as event_name, e.event_date,
                   ROW_NUMBER() OVER(PARTITION BY su.character_id ORDER BY e.event_date ASC) as spell_rank
            FROM spell_usage su
            JOIN spells s ON su.spell_id = s.spell_id
            JOIN events e ON su.event_id = e.event_id
        )
        SELECT c.full_name, fsr.spell_name, fsr.event_name, fsr.event_date
        FROM FirstSpellRank fsr JOIN characters c ON fsr.character_id = c.character_id
        WHERE fsr.spell_rank = 1 ORDER BY c.full_name;
    """,
    "Who travelled the most? (Visited most unique locations)": """
        SELECT c.full_name AS 'Character', COUNT(DISTINCT e.location_id) AS 'Distinct Locations Visited'
        FROM event_participation ep
        JOIN events e ON ep.event_id = e.event_id
        JOIN characters c ON ep.character_id = c.character_id
        GROUP BY c.character_id ORDER BY `Distinct Locations Visited` DESC LIMIT 5;
    """,
    "Most active Professors by event appearances": """
        SELECT c.full_name AS 'Professor', COUNT(*) AS 'Appearances'
        FROM event_participation ep
        JOIN characters c ON ep.character_id = c.character_id
        WHERE c.role LIKE '%Professor%'
        GROUP BY c.character_id ORDER BY `Appearances` DESC;
    """,
    "Characters involved in both Battles and Duels": """
        SELECT c.full_name, GROUP_CONCAT(DISTINCT e.event_type ORDER BY e.event_type) AS `Involved Event Types`
        FROM event_participation ep
        JOIN events e ON ep.event_id = e.event_id
        JOIN characters c ON ep.character_id = c.character_id
        WHERE e.event_type IN ('Battle', 'Duel')
        GROUP BY c.character_id HAVING COUNT(DISTINCT e.event_type) > 1
        ORDER BY c.full_name;
    """,
    "Deaths by Year": """
        SELECT death_year AS 'Year of Death', COUNT(*) AS 'Number of Deaths'
        FROM characters WHERE death_year IS NOT NULL
        GROUP BY death_year ORDER BY `Number of Deaths` DESC;
    """,

    # === Spell & Magic Insights ===
    "Top 10 Most Frequently Used Spells": """
        SELECT s.spell_name AS 'Spell', SUM(su.usage_count) AS 'Total Uses'
        FROM spell_usage su JOIN spells s ON su.spell_id = s.spell_id
        GROUP BY s.spell_name ORDER BY `Total Uses` DESC LIMIT 10;
    """,
    "Who Cast 'Avada Kedavra'?": """
        SELECT DISTINCT c.full_name AS 'Caster', e.name AS 'Event'
        FROM spell_usage su
        JOIN spells s ON su.spell_id = s.spell_id
        JOIN characters c ON su.character_id = c.character_id
        JOIN events e ON su.event_id = e.event_id
        WHERE s.spell_name = 'Avada Kedavra';
    """,
    "Who cast the Patronus Charm and when?": """
        SELECT c.full_name AS 'Caster', e.name AS 'Event', su.usage_count AS 'Times Cast'
        FROM spell_usage su
        JOIN characters c ON su.character_id = c.character_id
        JOIN events e ON su.event_id = e.event_id
        JOIN spells s ON su.spell_id = s.spell_id
        WHERE s.spell_name = 'Expecto Patronum';
    """,
    "Who used 'Expelliarmus' the most?": """
        SELECT c.full_name, SUM(su.usage_count) AS 'Times Cast'
        FROM spell_usage su
        JOIN spells s ON su.spell_id = s.spell_id
        JOIN characters c ON su.character_id = c.character_id
        WHERE s.spell_name = 'Expelliarmus'
        GROUP BY c.character_id ORDER BY `Times Cast` DESC;
    """,
    "Spells used in the Battle of Hogwarts": """
        SELECT s.spell_name AS 'Spell', COUNT(su.usage_count) as 'Times Used'
        FROM spell_usage su JOIN spells s ON su.spell_id = s.spell_id
        WHERE su.event_id = (SELECT event_id FROM events WHERE name = 'Battle of Hogwarts')
        GROUP BY s.spell_name ORDER BY `Times Used` DESC;
    """,
    "Characters who share the same Wand Core": """
        SELECT w.core AS 'Wand Core', GROUP_CONCAT(c.full_name ORDER BY c.full_name SEPARATOR ', ') AS 'Characters'
        FROM characters c JOIN wands w ON c.wand_id = w.wand_id
        WHERE w.core IS NOT NULL AND w.core != 'Unknown core'
        GROUP BY w.core ORDER BY COUNT(c.character_id) DESC;
    """,
    "Spells used only once in the entire series": """
        SELECT s.spell_name AS 'Spell Used Only Once'
        FROM spell_usage su JOIN spells s ON su.spell_id = s.spell_id
        GROUP BY su.spell_id HAVING SUM(su.usage_count) = 1;
    """,
    "All Curse spells and their effects": """
        SELECT spell_name AS 'Curse', effect AS 'Effect'
        FROM spells WHERE type = 'Curse' ORDER BY spell_name;
    """,
    "Spell types by number of uses": """
        SELECT s.type AS 'Spell Type', COUNT(*) AS 'Total Uses'
        FROM spell_usage su JOIN spells s ON su.spell_id = s.spell_id
        GROUP BY s.type ORDER BY `Total Uses` DESC;
    """,
    "Most reused wands": """
        SELECT CONCAT_WS(', ', w.wood, CONCAT(w.length_inches, '\"'), w.core) AS 'Wand', COUNT(c.character_id) AS 'Users'
        FROM characters c JOIN wands w ON c.wand_id = w.wand_id
        WHERE c.wand_id IS NOT NULL GROUP BY w.wand_id
        HAVING COUNT(c.character_id) > 1 ORDER BY Users DESC;
    """,

    # === Relationship & Dueling Insights ===
    "Top 5 Dueling Pairs (by events casting spells together)": """
        SELECT c1.full_name AS 'Character 1', c2.full_name AS 'Character 2', COUNT(DISTINCT su1.event_id) AS 'Events Together'
        FROM spell_usage su1
        JOIN spell_usage su2 ON su1.event_id = su2.event_id AND su1.character_id < su2.character_id
        JOIN characters c1 ON su1.character_id = c1.character_id
        JOIN characters c2 ON su2.character_id = c2.character_id
        GROUP BY `Character 1`, `Character 2` ORDER BY `Events Together` DESC LIMIT 5;
    """,
    "Characters present in the same events as Voldemort": """
        SELECT DISTINCT c.full_name AS 'Character Present with Voldemort'
        FROM event_participation ep1
        JOIN event_participation ep2 ON ep1.event_id = ep2.event_id
        JOIN characters c ON ep1.character_id = c.character_id
        WHERE ep2.character_id = (SELECT character_id FROM characters WHERE full_name = 'Tom Riddle (Voldemort)')
          AND ep1.character_id != ep2.character_id;
    """,

    # === Location & Event Insights ===
    "Most Crowded Events (by number of participants)": """
        SELECT e.name AS 'Event', COUNT(ep.character_id) AS 'Participants'
        FROM event_participation ep JOIN events e ON ep.event_id = e.event_id
        GROUP BY ep.event_id ORDER BY Participants DESC LIMIT 5;
    """,
    "Events with Highest Spell Intensity": """
        SELECT e.name AS 'Event', SUM(su.usage_count) AS 'Total Spells Cast'
        FROM spell_usage su JOIN events e ON su.event_id = e.event_id
        GROUP BY su.event_id ORDER BY `Total Spells Cast` DESC LIMIT 5;
    """,
    "Most Dangerous Locations (by Unforgivable Curses cast)": """
        SELECT l.name AS 'Location', COUNT(su.spell_id) AS 'Unforgivable Curses Cast'
        FROM spell_usage su
        JOIN spells s ON su.spell_id = s.spell_id
        JOIN events e ON su.event_id = e.event_id
        JOIN locations l ON e.location_id = l.location_id
        WHERE s.spell_name IN ('Avada Kedavra', 'Crucio', 'Imperio')
        GROUP BY l.name ORDER BY `Unforgivable Curses Cast` DESC;
    """,
    "Story Pace: Longest Gaps Between Events": """
        WITH EventTimeline AS (
            SELECT name as event_name, event_date, LAG(event_date, 1) OVER (ORDER BY event_date ASC) as previous_event_date FROM events
        )
        SELECT event_name as 'Event', DATEDIFF(event_date, previous_event_date) AS 'Days Since Last Event'
        FROM EventTimeline WHERE previous_event_date IS NOT NULL ORDER BY `Days Since Last Event` DESC LIMIT 10;
    """,
    "Locations where most spells were cast": """
        SELECT l.name AS 'Location', COUNT(*) AS 'Total Spells Cast'
        FROM spell_usage su
        JOIN events e ON su.event_id = e.event_id
        JOIN locations l ON e.location_id = l.location_id
        GROUP BY l.location_id ORDER BY `Total Spells Cast` DESC LIMIT 5;
    """,
    "All events at each location": """
        SELECT l.name AS 'Location', GROUP_CONCAT(e.name ORDER BY e.event_date SEPARATOR '; ') AS 'Events'
        FROM events e JOIN locations l ON e.location_id = l.location_id
        GROUP BY l.location_id ORDER BY COUNT(*) DESC;
    """,
    "Events in the final year of the war (1998)": """
        SELECT name AS 'Event', event_date AS 'Date'
        FROM events WHERE YEAR(event_date) = 1998 ORDER BY event_date;
    """,

    # === House Insights ===
    "House Character Counts": """
        SELECT h.house_name AS 'House', COUNT(c.character_id) AS 'Character Count'
        FROM characters c JOIN houses h ON c.house_id = h.house_id
        GROUP BY h.house_name ORDER BY `Character Count` DESC;
    """,
    "Death Count by House": """
        SELECT h.house_name AS 'House', COUNT(c.character_id) AS 'Deaths'
        FROM characters c JOIN houses h ON c.house_id = h.house_id
        WHERE c.death_year IS NOT NULL GROUP BY h.house_name ORDER BY Deaths DESC;
    """,
    "Blood Status Distribution by House": """
        SELECT h.house_name AS 'House', c.blood_status AS 'Blood Status', COUNT(*) AS 'Count'
        FROM characters c JOIN houses h ON c.house_id = h.house_id
        GROUP BY h.house_name, c.blood_status ORDER BY h.house_name, Count DESC;
    """,
    "Which House casts more spells per student?": """
        SELECT h.house_name AS 'House', COUNT(su.spell_id) / COUNT(DISTINCT c.character_id) AS 'Avg Spells per Student'
        FROM spell_usage su
        JOIN characters c ON su.character_id = c.character_id
        JOIN houses h ON c.house_id = h.house_id
        GROUP BY h.house_name ORDER BY `Avg Spells per Student` DESC;
    """,
    "Number of unique spells used by each House": """
        SELECT h.house_name AS 'House', COUNT(DISTINCT su.spell_id) AS 'Unique Spells'
        FROM spell_usage su
        JOIN characters c ON su.character_id = c.character_id
        JOIN houses h ON c.house_id = h.house_id
        GROUP BY h.house_name ORDER BY `Unique Spells` DESC;
    """
}

# ==============================================================================
# 4. UTILITY & HELPER FUNCTIONS
# ==============================================================================

def house_badge(house: str | None) -> str:
    cls = f"house-{house}" if house in ["Gryffindor", "Slytherin", "Ravenclaw", "Hufflepuff"] else "badge-neutral"
    label = house if house else "No House"
    return f'<span class="badge {cls}">{label}</span>'

def get_character_image(name: str) -> str:
    initials = "".join([n[0] for n in name.split()]).upper()
    return f"https://placehold.co/400x400/0b1020/EAE3D3?text={initials}&font=cinzel"


# ==============================================================================
# 5. PAGE DEFINITIONS
# ==============================================================================

def page_home():
    st.title("🪄 Hogwarts Unlocked")
    st.markdown("<p style='color:#D1D5DB;'>An interactive journey through the data of the wizarding world.</p>", unsafe_allow_html=True)
    st.markdown("---")

    chars_df = read_sql("SELECT character_id FROM characters;")
    spells_df = read_sql("SELECT spell_id FROM spells;")
    events_df = read_sql("SELECT event_id FROM events;")
    locations_df = read_sql("SELECT location_id FROM locations;")

    c1, c2, c3, c4 = st.columns(4)
    with c1: st.markdown(f'<div class="kpi-card"><div class="kpi-val">{len(chars_df)}</div><div class="kpi-label">Characters Chronicled</div></div>', unsafe_allow_html=True)
    with c2: st.markdown(f'<div class="kpi-card"><div class="kpi-val">{len(spells_df)}</div><div class="kpi-label">Spells Mastered</div></div>', unsafe_allow_html=True)
    with c3: st.markdown(f'<div class="kpi-card"><div class="kpi-val">{len(events_df)}</div><div class="kpi-label">Events Unfolded</div></div>', unsafe_allow_html=True)
    with c4: st.markdown(f'<div class="kpi-card"><div class="kpi-val">{len(locations_df)}</div><div class="kpi-label">Locations Discovered</div></div>', unsafe_allow_html=True)
    
    st.markdown("---")
    st.info("Select a page from the sidebar to begin your exploration!")


@st.cache_data(show_spinner="Summoning character records...")
def load_all_character_data() -> pd.DataFrame:
    q = """
        SELECT
            c.character_id, c.full_name, h.house_name, c.role, c.blood_status,
            c.birth_year, c.death_year, c.image_url, 
            CONCAT_WS(', ', w.wood, CONCAT(w.length_inches, '"'), w.core) AS wand
        FROM characters c
        LEFT JOIN houses h ON c.house_id = h.house_id
        LEFT JOIN wands w ON c.wand_id = w.wand_id
        ORDER BY c.full_name;
    """
    return read_sql(q)

def page_character_explorer():
    st.header("🧙‍♂️ Character Explorer")
    
    all_chars_df = load_all_character_data()
    
    selected_char_name = st.sidebar.selectbox(
        "Choose a Character", options=all_chars_df['full_name'],
        index=list(all_chars_df['full_name']).index("Harry Potter")
    )
    
    details = all_chars_df[all_chars_df['full_name'] == selected_char_name].iloc[0]
    selected_char_id = int(details['character_id'])

    c1, c2 = st.columns([1, 2])
    
    with c1: # Character Profile
        if pd.notna(details['image_url']):
            st.image(details['image_url'], use_column_width=True, caption=details['full_name'])
        else:
            st.image(get_character_image(details['full_name']), use_column_width=True)
            
        st.subheader(details['full_name'])
        st.markdown(house_badge(details['house_name']), unsafe_allow_html=True)
        st.caption(f"**Role:** {details['role']}")
        st.caption(f"**Blood Status:** {details['blood_status']}")
        st.caption(f"**Wand:** {details['wand']}")


    with c2: # Character Insights
        st.markdown("### Signature Spell")
        sig_spell_df = read_sql("WITH SpellRank AS (SELECT s.spell_name, SUM(su.usage_count) AS total_uses, ROW_NUMBER() OVER(PARTITION BY su.character_id ORDER BY SUM(su.usage_count) DESC) as rnk FROM spell_usage su JOIN spells s ON su.spell_id = s.spell_id WHERE su.character_id = %s GROUP BY s.spell_name, su.character_id) SELECT spell_name, total_uses FROM SpellRank WHERE rnk = 1;", (selected_char_id,))
        if not sig_spell_df.empty:
            st.metric(label="Most Used Spell", value=sig_spell_df.iloc[0]['spell_name'], delta=f"{sig_spell_df.iloc[0]['total_uses']} uses recorded")
        else:
            st.info(f"{selected_char_name} has no recorded spell usage.")

        st.markdown("### Event Appearances")
        events_df = read_sql("SELECT e.name, e.event_date, ep.role_in_event FROM event_participation ep JOIN events e ON ep.event_id = e.event_id WHERE ep.character_id = %s ORDER BY e.event_date;", (selected_char_id,))
        if not events_df.empty:
            st.dataframe(events_df.rename(columns={'name':'Event', 'event_date':'Date', 'role_in_event':'Role'}), use_container_width=True, hide_index=True)
        else:
             st.info(f"{selected_char_name} has no recorded event appearances.")

def page_pensieve_of_queries():
    st.header("🔮 The Pensieve of Queries")
    st.markdown("Select a pre-written incantation (a query) to extract memories (data) from the database.")

    # Organized questions into categories for a better user experience
    categories = {
        "Character Insights": [
            "Find all known Animagi and their forms",
            "Top 10 Most Active Characters (by event participation)",
            "Characters with highest spell usage count",
            "Characters with the most diverse spell usage",
            "Character's Last Known Event Before Death",
            "Character's Signature Spell (Most Used)",
            "Character's First Spell Ever Cast",
            "Who travelled the most? (Visited most unique locations)",
            "Most active Professors by event appearances",
            "Characters involved in both Battles and Duels",
            "Deaths by Year"
        ],
        "Spell & Magic Insights": [
            "Top 10 Most Frequently Used Spells",
            "Who Cast 'Avada Kedavra'?",
            "Who cast the Patronus Charm and when?",
            "Who used 'Expelliarmus' the most?",
            "Spells used in the Battle of Hogwarts",
            "Characters who share the same Wand Core",
            "Spells used only once in the entire series",
            "All Curse spells and their effects",
            "Spell types by number of uses",
            "Most reused wands"
        ],
        "Relationship & Dueling Insights": [
            "Top 5 Dueling Pairs (by events casting spells together)",
            "Characters present in the same events as Voldemort"
        ],
        "Location & Event Insights": [
            "Most Crowded Events (by number of participants)",
            "Events with Highest Spell Intensity",
            "Most Dangerous Locations (by Unforgivable Curses cast)",
            "Story Pace: Longest Gaps Between Events",
            "Locations where most spells were cast",
            "All events at each location",
            "Events in the final year of the war (1998)"
        ],
        "House Insights": [
            "House Character Counts",
            "Death Count by House",
            "Blood Status Distribution by House",
            "Which House casts more spells per student?",
            "Number of unique spells used by each House"
        ]
    }
    
    # Creating expanders for each category
    for category, questions in categories.items():
        with st.expander(f"**{category}**"):
            for question in questions:
                if st.button(question):
                    try:
                        df = read_sql(QUERIES[question])
                        st.subheader(f"Result for: {question}")
                        st.dataframe(df, use_container_width=True, hide_index=True)
                    except Exception as e:
                        st.exception(e)

# ==============================================================================
# 6. MAIN APP ROUTER
# ==============================================================================

st.sidebar.title("Navigation")
page_options = {
    "Home": "📜",
    "Character Explorer": "🧙‍♂️",
    "The Pensieve of Queries": "🔮"
}
selection = st.sidebar.radio("Go to", list(page_options.keys()), format_func=lambda page: f"{page_options[page]} {page}")

if selection == "Home":
    page_home()
elif selection == "Character Explorer":
    page_character_explorer()
elif selection == "The Pensieve of Queries":
    page_pensieve_of_queries()
