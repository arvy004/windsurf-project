// Scurry Web App JavaScript

// User Authentication System
let currentUser = {
    name: localStorage.getItem('userName') || 'there',
    level: parseInt(localStorage.getItem('userLevel') || '7'),
    xp: parseInt(localStorage.getItem('totalXP') || '0'),
    streak: parseInt(localStorage.getItem('userStreak') || '7')
};

// Time-based greeting function
function getGreetingForTime(date) {
    const hour = date.getHours();
    if (hour >= 5 && hour <= 11) return 'Good morning';
    if (hour >= 12 && hour <= 17) return 'Good afternoon';
    return 'Good evening';
}

// Update user greeting
function updateUserGreeting() {
    const greeting = getGreetingForTime(new Date());
    const greetingElement = document.getElementById('userGreeting');
    if (greetingElement) {
        const timePrefix = greetingElement.querySelector('.time-prefix');
        const userName = greetingElement.querySelector('.user-name');
        if (timePrefix) timePrefix.textContent = greeting;
        if (userName) userName.textContent = currentUser.name;
    }
    
    // Update level
    const levelElement = document.getElementById('userLevel');
    if (levelElement) {
        levelElement.textContent = currentUser.level;
    }
    
    // Update streak
    const streakElement = document.getElementById('streakDays');
    if (streakElement) {
        streakElement.textContent = `${currentUser.streak}-day streak`;
    }
}

// Initialize user data
function initializeUser() {
    // Check if user is logged in (for demo, we'll use localStorage)
    const savedName = localStorage.getItem('userName');
    if (!savedName) {
        // For demo, ask user for their name
        const name = prompt('Welcome to Scurry! What should we call you?', 'there');
        if (name) {
            currentUser.name = name;
            localStorage.setItem('userName', name);
        }
    } else {
        currentUser.name = savedName;
    }
    
    updateUserGreeting();
}

// Tab Navigation
document.addEventListener('DOMContentLoaded', function() {
    // Initialize user
    initializeUser();
    
    const tabButtons = document.querySelectorAll('.tab-btn');
    const tabPanes = document.querySelectorAll('.tab-pane');
    
    tabButtons.forEach(button => {
        button.addEventListener('click', () => {
            const targetTab = button.getAttribute('data-tab');
            
            // Remove active class from all tabs and buttons
            tabButtons.forEach(btn => btn.classList.remove('active'));
            tabPanes.forEach(pane => pane.classList.remove('active'));
            
            // Add active class to clicked button and corresponding tab
            button.classList.add('active');
            document.getElementById(targetTab).classList.add('active');
        });
    });
    
    // DO NOT initialize Memory Match game on load - PART NINE FIX
    // initMemoryMatch(); // REMOVED - This was causing auto-open
    
    // Leaderboard tabs - iOS Segmented Control
    const leaderboardSegments = document.querySelectorAll('.segment');
    leaderboardSegments.forEach(segment => {
        segment.addEventListener('click', () => {
            const indicator = segment.parentElement.querySelector('.active-indicator');
            const segmentIndex = Array.from(leaderboardSegments).indexOf(segment);
            
            // Update active states
            leaderboardSegments.forEach(s => s.classList.remove('active'));
            segment.classList.add('active');
            
            // Animate indicator
            const segmentWidth = segment.offsetWidth;
            const segmentLeft = segment.offsetLeft;
            indicator.style.width = `${segmentWidth}px`;
            indicator.style.transform = `translateX(${segmentLeft}px)`;
            
            // In a real app, this would load different leaderboard data
        });
    });
    
    // Initialize segmented control indicator position
    const activeSegment = document.querySelector('.segment.active');
    if (activeSegment) {
        const indicator = activeSegment.parentElement.querySelector('.active-indicator');
        if (indicator) {
            indicator.style.width = `${activeSegment.offsetWidth}px`;
            indicator.style.transform = `translateX(${activeSegment.offsetLeft}px)`;
        }
    }
    
    // Filter chips
    const filterChips = document.querySelectorAll('.chip');
    filterChips.forEach(chip => {
        chip.addEventListener('click', () => {
            filterChips.forEach(c => c.classList.remove('active'));
            chip.classList.add('active');
            // In a real app, this would filter the books
        });
    });
});

function openBookDetail(bookTitle) {
    showNotification(`Opening ${bookTitle} details...`);
    // In a real app, this would navigate to book detail page
}

// Enhanced Quiz System
let quizState = {
    questions: [
        {
            question: "In which year was Wiesel's family deported to the ghetto?",
            answers: ["1939", "1941", "1943", "1945"],
            correct: 1,
            difficulty: "Easy",
            xp: 10,
            explanation: "Wiesel's family was deported to the ghetto in 1941, several years before their deportation to concentration camps."
        },
        {
            question: "What was the first concentration camp Wiesel was sent to?",
            answers: ["Buchenwald", "Dachau", "Auschwitz", "Treblinka"],
            correct: 2,
            difficulty: "Easy",
            xp: 10,
            explanation: "Wiesel and his family were first sent to Auschwitz, where he was separated from his mother and sister."
        },
        {
            question: "What central theme does Wiesel explore throughout the memoir?",
            answers: ["Revenge", "Loss of Faith", "Forgiveness", "Hope"],
            correct: 1,
            difficulty: "Medium",
            xp: 20,
            explanation: "The loss of faith is a central theme as Wiesel questions how God could allow such suffering to exist."
        },
        {
            question: "Who accompanied Wiesel through most of his imprisonment?",
            answers: ["His mother", "His sister", "His father", "His friend"],
            correct: 2,
            difficulty: "Medium",
            xp: 20,
            explanation: "Wiesel's father was his constant companion through most of the ordeal until his death shortly before liberation."
        }
    ],
    currentQuestion: 0,
    selectedAnswer: null,
    score: 0,
    totalXP: 0,
    isComplete: false
};

// Modal Functions
function openDailySummary() {
    const modalHtml = `
        <div id="summaryModal" class="modal active">
            <div class="modal-content">
                <div class="modal-header">
                    <h2>Night - Daily Summary</h2>
                    <button class="close-btn" onclick="closeSummary()">&times;</button>
                </div>
                <div class="summary-content">
                    <div class="summary-tabs">
                        <button class="summary-tab active" onclick="showSummarySection('context')">Context</button>
                        <button class="summary-tab" onclick="showSummarySection('events')">Core Events</button>
                        <button class="summary-tab" onclick="showSummarySection('themes')">Themes</button>
                        <button class="summary-tab" onclick="showSummarySection('impact')">Why It Matters</button>
                    </div>
                    
                    <div class="summary-section active" id="context">
                        <h3>Context</h3>
                        <p>Written in 1956, this memoir emerged from Elie Wiesel's need to bear witness to the atrocities he witnessed as a teenager. The book became a foundational text for Holocaust literature and education worldwide.</p>
                    </div>
                    
                    <div class="summary-section" id="events">
                        <h3>Core Events</h3>
                        <p>Wiesel recounts his deportation from Romania to Auschwitz, where he was separated from his mother and sister. He and his father endured forced labor, starvation, and the death march to Buchenwald. His father's death shortly before liberation marked a profound turning point.</p>
                    </div>
                    
                    <div class="summary-section" id="themes">
                        <h3>Themes</h3>
                        <p>The memoir explores the loss of faith in the face of extreme suffering, the persistence of humanity amid dehumanization, and the moral responsibility to remember and testify. Wiesel questions how God could allow such suffering to exist.</p>
                    </div>
                    
                    <div class="summary-section" id="impact">
                        <h3>Why It Matters</h3>
                        <p>Night serves as both historical testimony and philosophical reflection on human nature. It reminds readers that genocide begins with dehumanization and that bearing witness is essential to preventing future atrocities.</p>
                    </div>
                </div>
                <div class="summary-actions">
                    <button class="primary-btn" onclick="markComplete()">Mark as Complete</button>
                    <button class="secondary-btn" onclick="openQuiz()">Take Quiz</button>
                </div>
            </div>
        </div>
    `;
    document.getElementById('modalContainer').innerHTML = modalHtml;
}

function closeSummary() {
    document.getElementById('modalContainer').innerHTML = '';
}

function showSummarySection(section) {
    // Hide all sections
    document.querySelectorAll('.summary-section').forEach(sec => {
        sec.classList.remove('active');
    });
    
    // Remove active class from all tabs
    document.querySelectorAll('.summary-tab').forEach(tab => {
        tab.classList.remove('active');
    });
    
    // Show selected section
    document.getElementById(section).classList.add('active');
    
    // Add active class to clicked tab
    event.target.classList.add('active');
}

function openQuiz() {
    closeSummary();
    quizState.currentQuestion = 0;
    quizState.selectedAnswer = null;
    quizState.score = 0;
    quizState.totalXP = 0;
    quizState.isComplete = false;
    
    const modalHtml = `
        <div id="quizModal" class="modal active">
            <div class="modal-content">
                <div class="modal-header">
                    <h2>Night Quiz</h2>
                    <button class="close-btn" onclick="closeQuiz()">&times;</button>
                </div>
                <div class="quiz-progress">
                    <div class="progress-bar">
                        <div class="progress-fill" id="quizProgress"></div>
                    </div>
                    <div class="progress-text">
                        <span id="questionNumber">1</span> of <span id="totalQuestions">${quizState.questions.length}</span>
                    </div>
                </div>
                <div class="quiz-content">
                    <div class="question-card">
                        <div class="question-header">
                            <span class="difficulty-badge" id="difficultyBadge">${quizState.questions[0].difficulty}</span>
                            <span class="xp-reward" id="xpReward">${quizState.questions[0].xp} XP</span>
                        </div>
                        <h3 id="questionText">${quizState.questions[0].question}</h3>
                    </div>
                    <div class="answers-container" id="answersContainer">
                        ${quizState.questions[0].answers.map((answer, index) => 
                            `<button class="answer-btn" onclick="selectAnswer(${index})">${answer}</button>`
                        ).join('')}
                    </div>
                    <div class="feedback" id="feedback" style="display: none;">
                        <div class="feedback-content">
                            <i class="fas fa-check-circle correct-icon" style="display: none;"></i>
                            <i class="fas fa-times-circle incorrect-icon" style="display: none;"></i>
                            <p id="feedbackText"></p>
                        </div>
                    </div>
                </div>
                <div class="quiz-controls">
                    <button class="primary-btn" id="submitBtn" onclick="submitAnswer()">Submit Answer</button>
                    <button class="primary-btn" id="nextBtn" onclick="nextQuestion()" style="display: none;">Next Question</button>
                </div>
            </div>
        </div>
    `;
    document.getElementById('modalContainer').innerHTML = modalHtml;
    updateQuizProgress();
}

function closeQuiz() {
    document.getElementById('modalContainer').innerHTML = '';
}

function selectAnswer(index) {
    quizState.selectedAnswer = index;
    
    // Update UI
    document.querySelectorAll('.answer-btn').forEach((btn, i) => {
        btn.classList.remove('selected');
        if (i === index) {
            btn.classList.add('selected');
        }
    });
}

function submitAnswer() {
    if (quizState.selectedAnswer === null) return;
    
    const currentQ = quizState.questions[quizState.currentQuestion];
    const isCorrect = quizState.selectedAnswer === currentQ.correct;
    
    // Show feedback
    const feedback = document.getElementById('feedback');
    const feedbackText = document.getElementById('feedbackText');
    const correctIcon = document.querySelector('.correct-icon');
    const incorrectIcon = document.querySelector('.incorrect-icon');
    
    feedback.style.display = 'block';
    feedbackText.textContent = currentQ.explanation;
    
    if (isCorrect) {
        quizState.score++;
        quizState.totalXP += currentQ.xp;
        document.querySelectorAll('.answer-btn')[quizState.selectedAnswer].classList.add('correct');
        correctIcon.style.display = 'block';
    } else {
        document.querySelectorAll('.answer-btn')[quizState.selectedAnswer].classList.add('incorrect');
        document.querySelectorAll('.answer-btn')[currentQ.correct].classList.add('correct');
        incorrectIcon.style.display = 'block';
    }
    
    // Disable all answer buttons
    document.querySelectorAll('.answer-btn').forEach(btn => {
        btn.disabled = true;
    });
    
    // Show next button
    document.getElementById('submitBtn').style.display = 'none';
    document.getElementById('nextBtn').style.display = 'block';
}

function nextQuestion() {
    quizState.currentQuestion++;
    
    if (quizState.currentQuestion >= quizState.questions.length) {
        showQuizResults();
        return;
    }
    
    const currentQ = quizState.questions[quizState.currentQuestion];
    
    // Update question
    document.getElementById('questionText').textContent = currentQ.question;
    document.getElementById('difficultyBadge').textContent = currentQ.difficulty;
    document.getElementById('xpReward').textContent = currentQ.xp + ' XP';
    
    // Update answers
    const answersContainer = document.getElementById('answersContainer');
    answersContainer.innerHTML = currentQ.answers.map((answer, index) => 
        `<button class="answer-btn" onclick="selectAnswer(${index})">${answer}</button>`
    ).join('');
    
    // Reset feedback
    document.getElementById('feedback').style.display = 'none';
    document.querySelector('.correct-icon').style.display = 'none';
    document.querySelector('.incorrect-icon').style.display = 'none';
    
    // Reset buttons
    document.getElementById('submitBtn').style.display = 'block';
    document.getElementById('nextBtn').style.display = 'none';
    
    quizState.selectedAnswer = null;
    updateQuizProgress();
}

function updateQuizProgress() {
    const progress = ((quizState.currentQuestion + 1) / quizState.questions.length) * 100;
    document.getElementById('quizProgress').style.width = progress + '%';
    document.getElementById('questionNumber').textContent = quizState.currentQuestion + 1;
}

function showQuizResults() {
    const perfectBonus = quizState.score === quizState.questions.length ? 50 : 0;
    const totalXP = quizState.totalXP + perfectBonus;
    
    const modalHtml = `
        <div id="quizResultsModal" class="modal active">
            <div class="modal-content">
                <div class="modal-header">
                    <h2>Quiz Complete!</h2>
                    <button class="close-btn" onclick="closeQuizResults()">&times;</button>
                </div>
                <div class="quiz-results">
                    <div class="results-header">
                        <i class="fas fa-trophy" style="font-size: 48px; color: var(--accent); margin-bottom: 16px;"></i>
                        <h3>You scored ${quizState.score} out of ${quizState.questions.length}</h3>
                    </div>
                    <div class="results-stats">
                        <div class="stat-row">
                            <span>Base XP:</span>
                            <span>${quizState.totalXP}</span>
                        </div>
                        ${perfectBonus > 0 ? `
                        <div class="stat-row">
                            <span>Perfect Bonus:</span>
                            <span style="color: var(--accent);">+${perfectBonus}</span>
                        </div>
                        ` : ''}
                        <div class="stat-row total">
                            <span>Total XP:</span>
                            <span style="color: var(--accent); font-weight: bold;">${totalXP}</span>
                        </div>
                    </div>
                </div>
                <div class="quiz-controls">
                    <button class="primary-btn" onclick="closeQuizResults()">Done</button>
                </div>
            </div>
        </div>
    `;
    document.getElementById('modalContainer').innerHTML = modalHtml;
    
    // Update user stats
    updateUserXP(totalXP);
    showConfetti();
}

function closeQuizResults() {
    document.getElementById('modalContainer').innerHTML = '';
}

function markComplete() {
    // Award daily completion XP
    updateUserXP(25);
    closeSummary();
    showNotification('Daily summary completed! +25 XP');
}

function updateUserXP(amount) {
    // Update XP display
    const totalXP = parseInt(localStorage.getItem('totalXP') || '0') + amount;
    localStorage.setItem('totalXP', totalXP);
    
    // Update UI if elements exist
    const xpElements = document.querySelectorAll('.total-xp');
    xpElements.forEach(el => {
        el.textContent = totalXP + ' XP';
    });
}

function showNotification(message) {
    const notification = document.createElement('div');
    notification.className = 'notification';
    notification.textContent = message;
    notification.style.cssText = `
        position: fixed;
        top: 20px;
        right: 20px;
        background: var(--primary);
        color: white;
        padding: 16px 24px;
        border-radius: 8px;
        z-index: 10000;
        animation: slideIn 0.3s ease;
    `;
    
    document.body.appendChild(notification);
    
    setTimeout(() => {
        notification.remove();
    }, 3000);
}

// Memory Match Game - PART NINE: MODAL FIX
let gameState = {
    cards: [],
    selectedCards: [],
    matchedPairs: 0,
    moves: 0,
    score: 100,
    isProcessing: false
};

const themes = ['Faith', 'Family', 'Survival', 'Memory', 'Justice'];
const events = ['Deportation', 'Auschwitz', 'Death March', 'Liberation', 'Testimony'];

function openMemoryMatch() {
    const modal = document.getElementById('memoryMatchModal');
    if (modal) {
        modal.classList.add('active');
        initMemoryMatch();
    }
}

function closeMemoryMatch() {
    const modal = document.getElementById('memoryMatchModal');
    if (modal) {
        modal.classList.add('closing');
        setTimeout(() => {
            modal.classList.remove('active', 'closing');
        }, 250);
    }
}

function initMemoryMatch() {
    const gameBoard = document.getElementById('gameBoard');
    if (!gameBoard) return;
    
    // Reset game state
    gameState = {
        cards: [],
        selectedCards: [],
        matchedPairs: 0,
        moves: 0,
        score: 100,
        isProcessing: false
    };
    
    // Create card pairs
    const cardPairs = [];
    themes.forEach((theme, index) => {
        cardPairs.push({ id: index * 2, type: 'theme', content: theme });
        cardPairs.push({ id: index * 2 + 1, type: 'theme', content: theme });
    });
    
    events.forEach((event, index) => {
        cardPairs.push({ id: (index + 5) * 2, type: 'event', content: event });
        cardPairs.push({ id: (index + 5) * 2 + 1, type: 'event', content: event });
    });
    
    // Shuffle cards
    gameState.cards = cardPairs.sort(() => Math.random() - 0.5);
    
    // Create game board
    gameBoard.innerHTML = '';
    gameBoard.style.display = 'grid';
    gameBoard.style.gridTemplateColumns = 'repeat(4, 1fr)';
    gameBoard.style.gap = '12px';
    
    gameState.cards.forEach((card, index) => {
        const cardElement = document.createElement('div');
        cardElement.className = 'memory-card';
        cardElement.dataset.index = index;
        cardElement.innerHTML = `
            <div class="card-front">?</div>
            <div class="card-back">${card.content}</div>
        `;
        
        cardElement.addEventListener('click', () => selectCard(index));
        gameBoard.appendChild(cardElement);
    });
    
    updateGameStats();
}

function selectCard(index) {
    if (gameState.isProcessing) return;
    
    const card = gameState.cards[index];
    const cardElement = document.querySelectorAll('.memory-card')[index];
    
    if (card.isFlipped || card.isMatched) return;
    
    // Flip the card
    card.isFlipped = true;
    cardElement.classList.add('flipped');
    
    gameState.selectedCards.push(index);
    
    if (gameState.selectedCards.length === 2) {
        gameState.isProcessing = true;
        gameState.moves++;
        
        const [index1, index2] = gameState.selectedCards;
        const card1 = gameState.cards[index1];
        const card2 = gameState.cards[index2];
        
        if (card1.content === card2.content) {
            // Match found
            setTimeout(() => {
                card1.isMatched = true;
                card2.isMatched = true;
                cardElement.classList.add('matched');
                document.querySelectorAll('.memory-card')[index2].classList.add('matched');
                
                gameState.matchedPairs++;
                gameState.score += 10;
                gameState.selectedCards = [];
                gameState.isProcessing = false;
                
                updateGameStats();
                
                if (gameState.matchedPairs === 5) {
                    // Game won
                    showNotification(`Memory Match Complete! Score: ${gameState.score}`);
                    updateUserXP(gameState.score);
                }
            }, 600);
        } else {
            // No match
            setTimeout(() => {
                card1.isFlipped = false;
                card2.isFlipped = false;
                cardElement.classList.remove('flipped');
                document.querySelectorAll('.memory-card')[index2].classList.remove('flipped');
                
                gameState.selectedCards = [];
                gameState.isProcessing = false;
                gameState.score = Math.max(0, gameState.score - 5);
                
                updateGameStats();
            }, 1000);
        }
    }
}

function updateGameStats() {
    const movesElement = document.getElementById('movesCount');
    const pairsElement = document.getElementById('pairsCount');
    const scoreElement = document.getElementById('gameScore');
    
    if (movesElement) movesElement.textContent = gameState.moves;
    if (pairsElement) pairsElement.textContent = `${gameState.matchedPairs}/5`;
    if (scoreElement) scoreElement.textContent = gameState.score;
}

// Game Functions
function openQuickQuiz() {
    showNotification('Quick Quiz coming soon!');
}

function openTimedChallenge() {
    showNotification('Timed Challenge coming soon!');
}

function openFlashcards() {
    showNotification('Flashcard Mode coming soon!');
}

function openSpeedRound() {
    showNotification('Speed Round coming soon!');
}

function openConceptMatch() {
    showNotification('Concept Match coming soon!');
}

function showConfetti() {
    // Simple confetti effect
    const colors = ['#5A4DFF', '#2ED3FF', '#B7FF3C', '#FF6B6B', '#4ECDC4'];
    const confettiCount = 50;
    
    for (let i = 0; i < confettiCount; i++) {
        createConfettiPiece(colors[Math.floor(Math.random() * colors.length)]);
    }
}

function createConfettiPiece(color) {
    const confetti = document.createElement('div');
    confetti.style.position = 'fixed';
    confetti.style.width = '10px';
    confetti.style.height = '10px';
    confetti.style.backgroundColor = color;
    confetti.style.left = Math.random() * window.innerWidth + 'px';
    confetti.style.top = '-10px';
    confetti.style.borderRadius = '50%';
    confetti.style.zIndex = '9999';
    confetti.style.pointerEvents = 'none';
    
    document.body.appendChild(confetti);
    
    // Animate falling
    let position = -10;
    let rotation = 0;
    let swayX = 0;
    let swayDirection = 1;
    
    const fallInterval = setInterval(() => {
        position += 5;
        rotation += 10;
        swayX += swayDirection * 2;
        
        if (Math.abs(swayX) > 20) {
            swayDirection *= -1;
        }
        
        confetti.style.top = position + 'px';
        confetti.style.transform = `translateX(${swayX}px) rotate(${rotation}deg)`;
        
        if (position > window.innerHeight) {
            clearInterval(fallInterval);
            confetti.remove();
        }
    }, 20);
}

// Simulated XP and level calculations
function calculateLevel(totalXP) {
    return Math.max(1, Math.floor(Math.sqrt(totalXP / 50)));
}

function xpNeededForNextLevel(totalXP) {
    const currentLevel = calculateLevel(totalXP);
    const nextLevelXP = (currentLevel + 1) * (currentLevel + 1) * 50;
    return nextLevelXP - totalXP;
}

// Simulated user data
const userData = {
    username: 'Arvy',
    totalXP: 2850,
    level: 7,
    currentStreak: 7,
    booksCompleted: 0,
    averageQuizScore: 0,
    isPremium: false,
    badges: [
        { id: 1, title: 'First Book', unlocked: false },
        { id: 2, title: '7 Day Streak', unlocked: false },
        { id: 3, title: '1000 XP', unlocked: false },
        { id: 4, title: 'Top 10 Weekly', unlocked: false }
    ]
};

// Simulated leaderboard data
const leaderboardData = {
    global: [
        { rank: 1, username: 'Bookworm92', avatar: 'fa-book', xp: 3420 },
        { rank: 2, username: 'QuizMaster', avatar: 'fa-gamepad', xp: 3100 },
        { rank: 3, username: 'Arvy', avatar: 'fa-user-circle', xp: 2850, isCurrentUser: true },
        { rank: 4, username: 'ReaderPro', avatar: 'fa-graduation-cap', xp: 2650 },
        { rank: 5, username: 'KnowledgeSeeker', avatar: 'fa-lightbulb', xp: 2400 }
    ],
    friends: [
        { rank: 1, username: 'Arvy', avatar: 'fa-user-circle', xp: 2850, isCurrentUser: true },
        { rank: 2, username: 'StudyBuddy', avatar: 'fa-user-friends', xp: 1980 }
    ],
    weekly: [
        { rank: 1, username: 'Bookworm92', avatar: 'fa-book', weeklyXP: 620, xp: 3420 },
        { rank: 2, username: 'QuizMaster', avatar: 'fa-gamepad', weeklyXP: 580, xp: 3100 },
        { rank: 3, username: 'Arvy', avatar: 'fa-user-circle', weeklyXP: 450, xp: 2850, isCurrentUser: true }
    ]
};

// Add some interactivity to buttons
document.addEventListener('click', function(e) {
    if (e.target.classList.contains('primary-btn')) {
        // Add a subtle animation
        e.target.style.transform = 'scale(0.95)';
        setTimeout(() => {
            e.target.style.transform = 'scale(1)';
        }, 100);
    }
});

// Smooth scroll for horizontal scrolling areas
document.querySelectorAll('.book-scroll').forEach(scrollArea => {
    let isDown = false;
    let startX;
    let scrollLeft;
    
    scrollArea.addEventListener('mousedown', (e) => {
        isDown = true;
        startX = e.pageX - scrollArea.offsetLeft;
        scrollLeft = scrollArea.scrollLeft;
    });
    
    scrollArea.addEventListener('mouseleave', () => {
        isDown = false;
    });
    
    scrollArea.addEventListener('mouseup', () => {
        isDown = false;
    });
    
    scrollArea.addEventListener('mousemove', (e) => {
        if (!isDown) return;
        e.preventDefault();
        const x = e.pageX - scrollArea.offsetLeft;
        const walk = (x - startX) * 2;
        scrollArea.scrollLeft = scrollLeft - walk;
    });
});

// Add keyboard navigation
document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') {
        // Close any open modals
        document.querySelectorAll('.modal.active').forEach(modal => {
            modal.classList.remove('active');
        });
    }
});

// Simulate real-time updates
setInterval(() => {
    // Update greeting based on time
    const hour = new Date().getHours();
    let greeting = 'Good evening';
    
    if (hour < 12) {
        greeting = 'Good morning';
    } else if (hour < 18) {
        greeting = 'Good afternoon';
    }
    
    const greetingElement = document.querySelector('.greeting');
    if (greetingElement) {
        greetingElement.textContent = `${greeting}, Arvy`;
    }
}, 60000); // Update every minute
