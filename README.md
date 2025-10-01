🪄 Hogwarts Unlocked: A Data Exploration of the Wizarding World
As a huge fan of the Harry Potter series, I've always been fascinated by the depth of its universe. This project, "Hogwarts Unlocked," is my attempt to explore that rich narrative through the lens of data. I wanted to see if I could quantify the story's events, character relationships, and magical patterns using a relational database.

This interactive web application is the result of that exploration. It's a tool for fellow fans and data enthusiasts to discover insights hidden within the pages of the books, from identifying a character's "signature spell" to finding the most dangerous locations in the wizarding world.

What's Inside?
The application is built around a custom MySQL database that I designed and populated with detailed information from across the Harry Potter saga. The Streamlit frontend provides a few key ways to explore this data:

Character Explorer: This is a deep dive into the profiles of the story's key figures. You can select any character to view their house, wand composition, and a complete timeline of their known event appearances.

The Pensieve of Queries: The analytical core of the app. I've written a comprehensive library of SQL queries to answer all sorts of questions, such as "Who were the most frequent dueling pairs?" or "Which House casts the most spells per student?". This page lets you run those queries and see the results instantly.

The Relationship Web: An interactive tool that maps out the intricate web of connections in the story. By selecting a character, you can see their entire inner circle of friends, family, rivals, and mentors.

My Process & Technologies
Building this was a fantastic learning experience. The project involved several key stages:

Database Design: I started by designing a relational schema in MySQL to model the story's entities—characters, spells, events, locations, and their complex relationships.

Data Curation: I manually curated and populated the database with a rich set of data points to ensure the analytics would be meaningful.

Query Development: I wrote a large suite of SQL queries, starting with simple lookups and progressing to complex analytical queries using CTEs, window functions, and self-joins to uncover deeper insights.

App Development: I used Python and the Streamlit framework to build an interactive frontend, focusing on creating a clean, intuitive, and thematically appropriate user experience.

Throughout this process, I leveraged Generative AI (including Google's Gemini and OpenAI's ChatGPT) as a collaborative partner to help brainstorm ideas, refine my code, and debug issues.

Primary Technologies: Python, SQL (MySQL), Streamlit, Pandas

Tools: VS Code, Git/GitHub, Anaconda

Future Scope
This project is a living portfolio piece that I plan to continue improving. Here are a few features on my roadmap:

The Divination Room: I'm exploring the possibility of integrating a Text-to-SQL AI model. This would allow users to ask questions in natural language, which the app would then attempt to convert into a database query.

Expanding the Universe: The current dataset is rich yet not enough to capture the wizarding world or the HP series in its entirety, and I'd love to expand it to include information from the other wizarding world lore to create an even more comprehensive data universe.

Advanced Visualizations: I plan to add more dynamic data visualizations, such as an interactive network graph to visualize character relationships or a filterable timeline of all major events.