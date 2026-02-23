// Scurry Web App JavaScript

// Tab Navigation
document.addEventListener('DOMContentLoaded', function() {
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
    
    // Initialize Memory Match game
    initMemoryMatch();
    
    // Leaderboard tabs
    const leaderboardTabs = document.querySelectorAll('.leaderboard-tab');
    leaderboardTabs.forEach(tab => {
        tab.addEventListener('click', () => {
            leaderboardTabs.forEach(t => t.classList.remove('active'));
            tab.classList.add('active');
            // In a real app, this would load different leaderboard data
        });
    });
    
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

// Memory Match Game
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
    const allItems = [...themes, ...events];
    gameState.cards = allItems.map((item, index) => ({
        id: index,
        content: item,
        type: index < themes.length ? 'theme' : 'event',
        isFlipped: false,
        isMatched: false
    })).sort(() => Math.random() - 0.5);
    
    // Render cards
    gameBoard.innerHTML = '';
    gameState.cards.forEach(card => {
        const cardElement = createCardElement(card);
        gameBoard.appendChild(cardElement);
    });
    
    updateGameStats();
}

function createCardElement(card) {
    const cardDiv = document.createElement('div');
    cardDiv.className = 'game-card';
    cardDiv.dataset.id = card.id;
    
    if (card.isFlipped || card.isMatched) {
        cardDiv.classList.add(card.isMatched ? 'matched' : 'flipped');
        cardDiv.innerHTML = `
            <div>
                <i class="fas ${card.type === 'theme' ? 'fa-brain' : 'fa-calendar'}"></i>
                <div>${card.content}</div>
            </div>
        `;
    } else {
        cardDiv.innerHTML = '<i class="fas fa-question"></i>';
    }
    
    cardDiv.addEventListener('click', () => flipCard(card.id));
    
    return cardDiv;
}

function flipCard(cardId) {
    if (gameState.isProcessing) return;
    
    const card = gameState.cards.find(c => c.id === cardId);
    if (!card || card.isFlipped || card.isMatched) return;
    
    // Flip the card
    card.isFlipped = true;
    gameState.selectedCards.push(card);
    
    // Update the UI
    const cardElement = document.querySelector(`[data-id="${cardId}"]`);
    cardElement.classList.add('flipped');
    cardElement.innerHTML = `
        <div>
            <i class="fas ${card.type === 'theme' ? 'fa-brain' : 'fa-calendar'}"></i>
            <div>${card.content}</div>
        </div>
    `;
    
    // Check for match if two cards are selected
    if (gameState.selectedCards.length === 2) {
        gameState.isProcessing = true;
        gameState.moves++;
        updateGameStats();
        
        setTimeout(() => checkForMatch(), 1000);
    }
}

function checkForMatch() {
    const [card1, card2] = gameState.selectedCards;
    
    // Check if they match (theme with event)
    const isMatch = (card1.type === 'theme' && card2.type === 'event') ||
                   (card1.type === 'event' && card2.type === 'theme');
    
    if (isMatch) {
        // Mark as matched
        card1.isMatched = true;
        card2.isMatched = true;
        
        const cardElement1 = document.querySelector(`[data-id="${card1.id}"]`);
        const cardElement2 = document.querySelector(`[data-id="${card2.id}"]`);
        
        cardElement1.classList.remove('flipped');
        cardElement1.classList.add('matched');
        cardElement2.classList.remove('flipped');
        cardElement2.classList.add('matched');
        
        gameState.matchedPairs++;
        
        // Check for game completion
        if (gameState.matchedPairs === themes.length) {
            setTimeout(() => {
                alert(`Game Complete! Score: ${gameState.score}`);
                showConfetti();
            }, 500);
        }
    } else {
        // Flip back
        card1.isFlipped = false;
        card2.isFlipped = false;
        
        const cardElement1 = document.querySelector(`[data-id="${card1.id}"]`);
        const cardElement2 = document.querySelector(`[data-id="${card2.id}"]`);
        
        cardElement1.classList.remove('flipped');
        cardElement1.innerHTML = '<i class="fas fa-question"></i>';
        cardElement2.classList.remove('flipped');
        cardElement2.innerHTML = '<i class="fas fa-question"></i>';
        
        // Decrease score
        gameState.score = Math.max(0, gameState.score - 2);
    }
    
    gameState.selectedCards = [];
    gameState.isProcessing = false;
    updateGameStats();
}

function updateGameStats() {
    document.getElementById('moves').textContent = gameState.moves;
    document.getElementById('pairs').textContent = `${gameState.matchedPairs}/${themes.length}`;
    document.getElementById('score').textContent = gameState.score;
}

function openMemoryMatch() {
    document.getElementById('memoryMatchModal').classList.add('active');
    initMemoryMatch();
}

function closeMemoryMatch() {
    document.getElementById('memoryMatchModal').classList.remove('active');
}

function openBookDetail(bookTitle) {
    // In a real app, this would navigate to book detail
    alert(`Opening details for ${bookTitle}`);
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
