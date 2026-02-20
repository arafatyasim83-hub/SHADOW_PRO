<!DOCTYPE html>
<html lang="en" class="light">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
    <title>Universal AI Chat</title>
    
    <script src="https://cdn.tailwindcss.com?plugins=typography"></script>
    <script>
        tailwind.config = {
            darkMode: 'class',
            theme: {
                extend: {
                    colors: {
                        gemini: {
                            bg: '#f0f4f9',
                            darkBg: '#131314',
                            sidebar: '#e9eef6',
                            darkSidebar: '#1e1f20',
                            userBubble: '#e3e3e3',
                            darkUserBubble: '#333538'
                        }
                    },
                    typography: (theme) => ({
                        DEFAULT: {
                            css: {
                                maxWidth: 'none',
                                color: theme('colors.gray.800'),
                                a: { color: theme('colors.blue.600') },
                                pre: { backgroundColor: theme('colors.gray.800'), color: theme('colors.gray.100') },
                                code: { color: theme('colors.pink.600') },
                            }
                        },
                        invert: {
                            css: {
                                color: theme('colors.gray.200'),
                                a: { color: theme('colors.blue.400') },
                                pre: { backgroundColor: theme('colors.gray.900') },
                                code: { color: theme('colors.pink.400') },
                            }
                        }
                    })
                }
            }
        }
    </script>

    <script src="https://cdn.jsdelivr.net/npm/marked/marked.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/dompurify@3.0.6/dist/purify.min.js"></script>

    <style>
        /* Custom Scrollbar for a cleaner look */
        ::-webkit-scrollbar {
            width: 8px;
            height: 8px;
        }
        ::-webkit-scrollbar-track {
            background: transparent;
        }
        ::-webkit-scrollbar-thumb {
            background: #cbd5e1;
            border-radius: 4px;
        }
        .dark ::-webkit-scrollbar-thumb {
            background: #475569;
        }
        /* Markdown overrides */
        .prose pre { padding: 1rem; border-radius: 0.5rem; overflow-x: auto; }
        .typing-cursor::after {
            content: '▋';
            animation: blink 1s step-start infinite;
            margin-left: 2px;
            color: #3b82f6;
        }
        @keyframes blink { 50% { opacity: 0; } }
        /* Prevent textarea outline on focus */
        textarea:focus { outline: none; box-shadow: none; }
    </style>
</head>
<body class="bg-white dark:bg-gemini-darkBg text-gray-800 dark:text-gray-200 transition-colors duration-200 antialiased selection:bg-blue-200 selection:text-blue-900 dark:selection:bg-blue-900 dark:selection:text-blue-200 overflow-hidden">

    <div id="loading" class="fixed inset-0 z-[100] flex flex-col items-center justify-center bg-white dark:bg-gemini-darkBg transition-opacity duration-300">
        <svg class="animate-spin -ml-1 mr-3 h-10 w-10 text-blue-500" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
            <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
            <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
        </svg>
        <div class="mt-4 text-lg font-medium text-gray-700 dark:text-gray-300">Loading App...</div>
    </div>

    <div id="app" class="flex h-[100dvh] w-full hidden opacity-0 transition-opacity duration-300 relative">
        
        <div id="sidebar-overlay" class="fixed inset-0 bg-black/50 z-40 hidden md:hidden backdrop-blur-sm transition-opacity"></div>

        <aside id="sidebar" class="fixed inset-y-0 left-0 z-50 w-72 transform -translate-x-full md:relative md:translate-x-0 transition-transform duration-300 ease-in-out bg-gemini-sidebar dark:bg-gemini-darkSidebar flex flex-col h-[100dvh]">
            <div class="p-4 flex items-center justify-between shrink-0">
                <button id="new-chat-btn" class="flex-1 flex items-center justify-center gap-2 bg-white dark:bg-[#282a2c] hover:bg-gray-100 dark:hover:bg-gray-700 text-gray-800 dark:text-gray-200 px-4 py-2.5 rounded-full font-medium transition-all shadow-sm">
                    <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4"></path></svg>
                    New Chat
                </button>
                <button id="close-sidebar-btn" class="md:hidden ml-2 p-2 rounded-full hover:bg-gray-200 dark:hover:bg-gray-700 text-gray-500">
                    <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path></svg>
                </button>
            </div>

            <div class="flex-1 overflow-y-auto px-3 py-2 space-y-1" id="chat-history-container">
                </div>

            <div class="p-4 shrink-0 border-t border-gray-200 dark:border-gray-700/50">
                <button id="settings-btn" class="w-full flex items-center gap-3 px-3 py-2.5 rounded-lg hover:bg-gray-200 dark:hover:bg-gray-800 text-sm font-medium transition-colors">
                    <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10.325 4.317c.426-1.756 2.924-1.756 3.35 0a1.724 1.724 0 002.573 1.066c1.543-.94 3.31.826 2.37 2.37a1.724 1.724 0 001.065 2.572c1.756.426 1.756 2.924 0 3.35a1.724 1.724 0 00-1.066 2.573c.94 1.543-.826 3.31-2.37 2.37a1.724 1.724 0 00-2.572 1.065c-.426 1.756-2.924 1.756-3.35 0a1.724 1.724 0 00-2.573-1.066c-1.543.94-3.31-.826-2.37-2.37a1.724 1.724 0 00-1.065-2.572c-1.756-.426-1.756-2.924 0-3.35a1.724 1.724 0 001.066-2.573c-.94-1.543.826-3.31 2.37-2.37.996.608 2.296.07 2.572-1.065z"></path><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"></path></svg>
                    Settings
                </button>
                <div class="mt-2 flex items-center justify-between px-3 py-2">
                    <span class="text-sm font-medium">Dark Mode</span>
                    <button id="theme-toggle" class="relative inline-flex h-6 w-11 items-center rounded-full bg-gray-300 dark:bg-blue-600 transition-colors focus:outline-none">
                        <span id="theme-toggle-dot" class="inline-block h-4 w-4 transform rounded-full bg-white transition-transform translate-x-1 dark:translate-x-6"></span>
                    </button>
                </div>
            </div>
        </aside>

        <main class="flex-1 flex flex-col h-[100dvh] min-w-0 bg-white dark:bg-gemini-darkBg relative">
            <header class="md:hidden flex items-center justify-between p-4 bg-white dark:bg-gemini-darkBg shrink-0 z-10 border-b border-gray-100 dark:border-gray-800">
                <button id="open-sidebar-btn" class="p-2 -ml-2 text-gray-600 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-800 rounded-full">
                    <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 12h16M4 18h16"></path></svg>
                </button>
                <h1 class="font-semibold text-lg" id="mobile-chat-title">New Chat</h1>
                <div class="w-10"></div> </header>

            <div id="messages-container" class="flex-1 overflow-y-auto p-4 sm:p-6 md:p-8 space-y-6 scroll-smooth">
                </div>

            <div class="shrink-0 p-4 sm:p-6 bg-gradient-to-t from-white via-white to-transparent dark:from-gemini-darkBg dark:via-gemini-darkBg dark:to-transparent">
                <div class="max-w-4xl mx-auto relative">
                    <form id="chat-form" class="relative flex items-end bg-gemini-bg dark:bg-[#1e1f20] rounded-3xl border border-transparent dark:border-gray-700/50 focus-within:ring-1 focus-within:ring-blue-500 focus-within:border-blue-500 focus-within:shadow-md transition-all">
                        <textarea id="chat-input" rows="1" class="w-full max-h-48 py-3.5 pl-5 pr-12 bg-transparent border-none resize-none m-0 text-base placeholder-gray-500 dark:placeholder-gray-400 focus:ring-0" placeholder="Type a message... (Shift+Enter for new line)"></textarea>
                        <button type="submit" id="send-btn" class="absolute right-2 bottom-2 p-2 text-gray-400 hover:text-blue-500 dark:hover:text-blue-400 disabled:opacity-50 transition-colors rounded-full hover:bg-gray-200 dark:hover:bg-gray-700">
                            <svg class="w-5 h-5 rotate-90" fill="currentColor" viewBox="0 0 20 20"><path d="M10.894 2.553a1 1 0 00-1.788 0l-7 14a1 1 0 001.169 1.409l5-1.429A1 1 0 009 15.571V11a1 1 0 112 0v4.571a1 1 0 00.725.962l5 1.428a1 1 0 001.17-1.408l-7-14z"></path></svg>
                        </button>
                    </form>
                    <div class="text-center mt-2 text-xs text-gray-400 dark:text-gray-500">
                        AI can make mistakes. Consider verifying important information.
                    </div>
                </div>
            </div>
        </main>
    </div>

    <div id="settings-modal" class="fixed inset-0 z-[60] bg-black/60 hidden items-center justify-center backdrop-blur-sm p-4 opacity-0 transition-opacity">
        <div class="bg-white dark:bg-[#1e1f20] rounded-2xl w-full max-w-md shadow-2xl transform scale-95 transition-transform duration-200" id="settings-modal-content">
            <div class="p-6">
                <h2 class="text-xl font-bold mb-4">Settings</h2>
                
                <div class="space-y-4">
                    <div>
                        <label class="block text-sm font-medium mb-1">OpenRouter API Key <span class="text-red-500">*</span></label>
                        <input type="password" id="setting-api-key" placeholder="sk-or-v1-..." class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-800 focus:ring-2 focus:ring-blue-500 focus:border-blue-500 outline-none">
                    </div>
                    
                    <div>
                        <label class="block text-sm font-medium mb-1">Model</label>
                        <input type="text" id="setting-model" placeholder="deepseek/deepseek-r1:free" value="deepseek/deepseek-r1:free" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-800 focus:ring-2 focus:ring-blue-500 outline-none">
                    </div>

                    <div>
                        <label class="block text-sm font-medium mb-1">Global System Prompt</label>
                        <textarea id="setting-system-prompt" rows="3" placeholder="You are a helpful AI assistant..." class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-800 focus:ring-2 focus:ring-blue-500 outline-none resize-none"></textarea>
                    </div>
                </div>

                <div class="mt-6 flex justify-end gap-3">
                    <button id="settings-cancel-btn" class="px-4 py-2 rounded-lg text-gray-600 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700 font-medium transition-colors">Cancel</button>
                    <button id="settings-save-btn" class="px-4 py-2 rounded-lg bg-blue-600 hover:bg-blue-700 text-white font-medium transition-colors shadow-sm">Save Defaults</button>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Use an IIFE and Try-Catch to prevent global namespace pollution and handle init errors
        (() => {
            try {
                // ==========================================
                // 1. STATE MANAGEMENT
                // ==========================================
                const DEFAULT_MODEL = 'deepseek/deepseek-r1:free';
                
                let state = {
                    chats: [],
                    activeChatId: null,
                    settings: {
                        apiKey: '',
                        model: DEFAULT_MODEL,
                        darkMode: false,
                        systemPrompt: ''
                    }
                };

                let isGenerating = false;
                let abortController = null;

                // ==========================================
                // 2. DOM ELEMENTS
                // ==========================================
                const els = {
                    loading: document.getElementById('loading'),
                    app: document.getElementById('app'),
                    sidebar: document.getElementById('sidebar'),
                    sidebarOverlay: document.getElementById('sidebar-overlay'),
                    openSidebarBtn: document.getElementById('open-sidebar-btn'),
                    closeSidebarBtn: document.getElementById('close-sidebar-btn'),
                    newChatBtn: document.getElementById('new-chat-btn'),
                    chatHistoryContainer: document.getElementById('chat-history-container'),
                    themeToggle: document.getElementById('theme-toggle'),
                    themeToggleDot: document.getElementById('theme-toggle-dot'),
                    settingsBtn: document.getElementById('settings-btn'),
                    settingsModal: document.getElementById('settings-modal'),
                    settingsModalContent: document.getElementById('settings-modal-content'),
                    settingsSaveBtn: document.getElementById('settings-save-btn'),
                    settingsCancelBtn: document.getElementById('settings-cancel-btn'),
                    settingApiKey: document.getElementById('setting-api-key'),
                    settingModel: document.getElementById('setting-model'),
                    settingSystemPrompt: document.getElementById('setting-system-prompt'),
                    mobileChatTitle: document.getElementById('mobile-chat-title'),
                    messagesContainer: document.getElementById('messages-container'),
                    chatForm: document.getElementById('chat-form'),
                    chatInput: document.getElementById('chat-input'),
                    sendBtn: document.getElementById('send-btn')
                };

                // Configure Marked.js
                marked.setOptions({ breaks: true, gfm: true });

                // ==========================================
                // 3. CORE LOGIC & STORAGE
                // ==========================================
                function generateId() {
                    return Date.now().toString(36) + Math.random().toString(36).substring(2);
                }

                function loadData() {
                    const savedState = localStorage.getItem('universalAiChatState');
                    if (savedState) {
                        try {
                            const parsed = JSON.parse(savedState);
                            state.chats = parsed.chats || [];
                            state.activeChatId = parsed.activeChatId || null;
                            state.settings = { ...state.settings, ...(parsed.settings || {}) };
                        } catch (e) {
                            console.error("Failed to parse local storage", e);
                        }
                    }
                    
                    // Fallback to default model if empty
                    if (!state.settings.model) state.settings.model = DEFAULT_MODEL;

                    // Apply Theme
                    applyTheme(state.settings.darkMode);

                    // Ensure at least one chat
                    if (state.chats.length === 0) {
                        createNewChat();
                    } else if (!state.activeChatId || !state.chats.find(c => c.id === state.activeChatId)) {
                        state.activeChatId = state.chats[0].id;
                    }
                }

                function saveData() {
                    try {
                        localStorage.setItem('universalAiChatState', JSON.stringify(state));
                    } catch (e) {
                        console.error("Local storage quota exceeded or unavailable.", e);
                    }
                }

                // ==========================================
                // 4. UI RENDERERS
                // ==========================================
                function applyTheme(isDark) {
                    if (isDark) {
                        document.documentElement.classList.add('dark');
                        els.themeToggle.classList.replace('bg-gray-300', 'bg-blue-600');
                        els.themeToggleDot.classList.replace('translate-x-1', 'translate-x-6');
                    } else {
                        document.documentElement.classList.remove('dark');
                        els.themeToggle.classList.replace('bg-blue-600', 'bg-gray-300');
                        els.themeToggleDot.classList.replace('translate-x-6', 'translate-x-1');
                    }
                }

                function renderSidebar() {
                    els.chatHistoryContainer.innerHTML = '';
                    
                    state.chats.sort((a, b) => b.updatedAt - a.updatedAt).forEach(chat => {
                        const isActive = chat.id === state.activeChatId;
                        
                        const div = document.createElement('div');
                        div.className = `group flex items-center justify-between px-3 py-2.5 rounded-lg cursor-pointer transition-colors ${isActive ? 'bg-blue-100/50 dark:bg-blue-900/30 text-blue-700 dark:text-blue-300 font-medium' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-200/50 dark:hover:bg-gray-700/50'}`;
                        div.onclick = () => switchChat(chat.id);

                        const titleSpan = document.createElement('span');
                        titleSpan.className = 'truncate flex-1 text-sm';
                        titleSpan.textContent = chat.title || 'New Chat';
                        div.appendChild(titleSpan);

                        // Actions (Rename, Delete)
                        const actionsDiv = document.createElement('div');
                        actionsDiv.className = `flex items-center gap-1 opacity-0 group-hover:opacity-100 transition-opacity ${isActive ? 'opacity-100' : ''}`;
                        
                        const renameBtn = document.createElement('button');
                        renameBtn.innerHTML = '<svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.232 5.232l3.536 3.536m-2.036-5.036a2.5 2.5 0 113.536 3.536L6.5 21.036H3v-3.572L16.732 3.732z"></path></svg>';
                        renameBtn.className = 'p-1 hover:text-blue-500 rounded';
                        renameBtn.onclick = (e) => { e.stopPropagation(); renameChat(chat.id); };

                        const deleteBtn = document.createElement('button');
                        deleteBtn.innerHTML = '<svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"></path></svg>';
                        deleteBtn.className = 'p-1 hover:text-red-500 rounded';
                        deleteBtn.onclick = (e) => { e.stopPropagation(); deleteChat(chat.id); };

                        actionsDiv.appendChild(renameBtn);
                        actionsDiv.appendChild(deleteBtn);
                        div.appendChild(actionsDiv);

                        els.chatHistoryContainer.appendChild(div);
                    });
                }

                function renderMessages() {
                    const activeChat = state.chats.find(c => c.id === state.activeChatId);
                    els.messagesContainer.innerHTML = '';

                    if (!activeChat) return;

                    els.mobileChatTitle.textContent = activeChat.title || 'New Chat';

                    if (activeChat.messages.length === 0) {
                        // Welcome Screen
                        els.messagesContainer.innerHTML = `
                            <div class="flex flex-col items-center justify-center h-full text-center px-4 fade-in">
                                <div class="w-16 h-16 bg-gradient-to-br from-blue-400 to-purple-500 rounded-full flex items-center justify-center mb-6 shadow-lg">
                                    <svg class="w-8 h-8 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 10V3L4 14h7v7l9-11h-7z"></path></svg>
                                </div>
                                <h2 class="text-3xl font-semibold mb-2 bg-clip-text text-transparent bg-gradient-to-r from-blue-500 to-purple-500">How can I help you today?</h2>
                                <p class="text-gray-500 dark:text-gray-400 max-w-md">Type a message below to start chatting using the Universal AI interface.</p>
                            </div>
                        `;
                        return;
                    }

                    activeChat.messages.forEach(msg => appendMessageToUI(msg.role, msg.content));
                    scrollToBottom();
                }

                function appendMessageToUI(role, content, isStreaming = false) {
                    const wrapper = document.createElement('div');
                    wrapper.className = `flex w-full ${role === 'user' ? 'justify-end' : 'justify-start'}`;

                    const bubble = document.createElement('div');
                    
                    if (role === 'user') {
                        bubble.className = 'bg-gemini-userBubble dark:bg-gemini-darkUserBubble text-gray-800 dark:text-gray-100 max-w-[85%] sm:max-w-[75%] rounded-2xl rounded-tr-sm px-5 py-3.5 prose dark:prose-invert prose-p:my-0 break-words';
                        bubble.textContent = content; // User input is raw text, prevent accidental HTML
                    } else {
                        // AI Bubble
                        bubble.className = 'bg-transparent text-gray-800 dark:text-gray-200 max-w-[100%] sm:max-w-[85%] px-2 sm:px-4 py-2 prose dark:prose-invert break-words';
                        // Sanitize and Parse Markdown
                        const html = DOMPurify.sanitize(marked.parse(content));
                        bubble.innerHTML = html;
                        
                        if (isStreaming) {
                            bubble.classList.add('typing-cursor');
                        }
                    }

                    wrapper.appendChild(bubble);
                    
                    // Remove welcome screen if present
                    if (els.messagesContainer.querySelector('.fade-in')) {
                        els.messagesContainer.innerHTML = '';
                    }

                    els.messagesContainer.appendChild(wrapper);
                    scrollToBottom();
                    return bubble; // Return DOM element for stream updates
                }

                function scrollToBottom() {
                    els.messagesContainer.scrollTo({
                        top: els.messagesContainer.scrollHeight,
                        behavior: 'smooth'
                    });
                }

                // ==========================================
                // 5. CHAT ACTIONS
                // ==========================================
                function createNewChat() {
                    if (isGenerating) return;
                    const newChat = {
                        id: generateId(),
                        title: 'New Chat',
                        messages: [],
                        updatedAt: Date.now()
                    };
                    state.chats.unshift(newChat);
                    state.activeChatId = newChat.id;
                    saveData();
                    renderSidebar();
                    renderMessages();
                    if (window.innerWidth < 768) toggleSidebar(false);
                    els.chatInput.focus();
                }

                function switchChat(id) {
                    if (isGenerating) return;
                    state.activeChatId = id;
                    saveData();
                    renderSidebar();
                    renderMessages();
                    if (window.innerWidth < 768) toggleSidebar(false);
                }

                function renameChat(id) {
                    const chat = state.chats.find(c => c.id === id);
                    if (!chat) return;
                    const newTitle = prompt('Enter new chat name:', chat.title);
                    if (newTitle !== null && newTitle.trim() !== '') {
                        chat.title = newTitle.trim();
                        chat.updatedAt = Date.now();
                        saveData();
                        renderSidebar();
                        if (state.activeChatId === id) els.mobileChatTitle.textContent = chat.title;
                    }
                }

                function deleteChat(id) {
                    if (confirm('Are you sure you want to delete this chat?')) {
                        state.chats = state.chats.filter(c => c.id !== id);
                        if (state.chats.length === 0) {
                            createNewChat();
                        } else if (state.activeChatId === id) {
                            state.activeChatId = state.chats[0].id;
                        }
                        saveData();
                        renderSidebar();
                        renderMessages();
                    }
                }

                // ==========================================
                // 6. API COMMUNICATION (STREAMING)
                // ==========================================
                async function handleSendMessage(e) {
                    if (e) e.preventDefault();
                    if (isGenerating) return;

                    const content = els.chatInput.value.trim();
                    if (!content) return;

                    if (!state.settings.apiKey) {
                        alert('Please set your OpenRouter API Key in Settings first.');
                        openSettings();
                        return;
                    }

                    const activeChat = state.chats.find(c => c.id === state.activeChatId);
                    if (!activeChat) return;

                    // Update UI immediately
                    els.chatInput.value = '';
                    els.chatInput.style.height = 'auto'; // Reset height
                    activeChat.messages.push({ role: 'user', content });
                    activeChat.updatedAt = Date.now();
                    
                    // Generate title if first message
                    if (activeChat.messages.length === 1) {
                        activeChat.title = content.length > 30 ? content.substring(0, 30) + '...' : content;
                        renderSidebar();
                    }

                    appendMessageToUI('user', content);
                    saveData();

                    // Prepare API call
                    isGenerating = true;
                    updateUIState(true);

                    // Create placeholder for AI response
                    const aiBubble = appendMessageToUI('assistant', '', true);
                    let aiFullContent = "";

                    // Construct payload
                    let payloadMessages = [];
                    if (state.settings.systemPrompt) {
                        payloadMessages.push({ role: 'system', content: state.settings.systemPrompt });
                    }
                    payloadMessages = payloadMessages.concat(activeChat.messages);

                    try {
                        abortController = new AbortController();
                        const response = await fetch('https://openrouter.ai/api/v1/chat/completions', {
                            method: 'POST',
                            headers: {
                                'Content-Type': 'application/json',
                                'Authorization': `Bearer ${state.settings.apiKey}`,
                                'HTTP-Referer': window.location.origin,
                                'X-Title': 'Universal AI Chat'
                            },
                            body: JSON.stringify({
                                model: state.settings.model || DEFAULT_MODEL,
                                messages: payloadMessages,
                                stream: true
                            }),
                            signal: abortController.signal
                        });

                        if (!response.ok) {
                            const errText = await response.text();
                            throw new Error(`API Error ${response.status}: ${errText}`);
                        }

                        const reader = response.body.getReader();
                        const decoder = new TextDecoder("utf-8");
                        let buffer = "";

                        while (true) {
                            const { done, value } = await reader.read();
                            if (done) break;

                            buffer += decoder.decode(value, { stream: true });
                            const lines = buffer.split('\n');
                            buffer = lines.pop(); // Keep incomplete line

                            for (const line of lines) {
                                if (line.trim() === 'data: [DONE]') continue;
                                if (line.startsWith('data: ')) {
                                    try {
                                        const data = JSON.parse(line.slice(6));
                                        if (data.choices && data.choices[0].delta && data.choices[0].delta.content) {
                                            const chunk = data.choices[0].delta.content;
                                            aiFullContent += chunk;
                                            
                                            // Efficient update: sanitize and parse
                                            aiBubble.innerHTML = DOMPurify.sanitize(marked.parse(aiFullContent));
                                            
                                            // Auto-scroll logic if close to bottom
                                            const threshold = 100;
                                            const position = els.messagesContainer.scrollHeight - els.messagesContainer.scrollTop - els.messagesContainer.clientHeight;
                                            if (position < threshold) {
                                                scrollToBottom();
                                            }
                                        }
                                    } catch (e) {
                                        // Ignore parse errors on incomplete chunks
                                    }
                                }
                            }
                        }
                    } catch (error) {
                        if (error.name !== 'AbortError') {
                            console.error("Chat Error:", error);
                            aiFullContent += `\n\n**Error:** ${error.message}`;
                            aiBubble.innerHTML = DOMPurify.sanitize(marked.parse(aiFullContent));
                        }
                    } finally {
                        isGenerating = false;
                        updateUIState(false);
                        aiBubble.classList.remove('typing-cursor');
                        
                        // Save final message to state
                        if (aiFullContent) {
                            activeChat.messages.push({ role: 'assistant', content: aiFullContent });
                            activeChat.updatedAt = Date.now();
                            saveData();
                        }
                        els.chatInput.focus();
                    }
                }

                function updateUIState(generating) {
                    if (generating) {
                        els.sendBtn.innerHTML = '<svg class="w-5 h-5 text-gray-500" fill="currentColor" viewBox="0 0 24 24"><path d="M6 6h12v12H6z"></path></svg>'; // Stop icon
                        els.sendBtn.classList.add('animate-pulse');
                        // Change submit handler to abort
                        els.chatForm.onsubmit = (e) => {
                            e.preventDefault();
                            if (abortController) abortController.abort();
                        };
                    } else {
                        els.sendBtn.innerHTML = '<svg class="w-5 h-5 rotate-90" fill="currentColor" viewBox="0 0 20 20"><path d="M10.894 2.553a1 1 0 00-1.788 0l-7 14a1 1 0 001.169 1.409l5-1.429A1 1 0 009 15.571V11a1 1 0 112 0v4.571a1 1 0 00.725.962l5 1.428a1 1 0 001.17-1.408l-7-14z"></path></svg>';
                        els.sendBtn.classList.remove('animate-pulse');
                        els.chatForm.onsubmit = handleSendMessage;
                    }
                }

                // ==========================================
                // 7. EVENT LISTENERS & HELPERS
                // ==========================================
                
                // Textarea Auto-resize
                els.chatInput.addEventListener('input', function() {
                    this.style.height = 'auto';
                    this.style.height = Math.min(this.scrollHeight, 192) + 'px'; // Max height ~192px
                });

                // Enter to send, Shift+Enter for new line
                els.chatInput.addEventListener('keydown', function(e) {
                    if (e.key === 'Enter' && !e.shiftKey) {
                        e.preventDefault();
                        if (this.value.trim() !== '') handleSendMessage();
                    }
                });

                // Setup default form submit
                els.chatForm.onsubmit = handleSendMessage;

                // Sidebar Mobile Toggles
                function toggleSidebar(show) {
                    if (show) {
                        els.sidebar.classList.remove('-translate-x-full');
                        els.sidebarOverlay.classList.remove('hidden');
                        setTimeout(() => els.sidebarOverlay.classList.remove('opacity-0'), 10);
                    } else {
                        els.sidebar.classList.add('-translate-x-full');
                        els.sidebarOverlay.classList.add('opacity-0');
                        setTimeout(() => els.sidebarOverlay.classList.add('hidden'), 300);
                    }
                }

                els.openSidebarBtn.onclick = () => toggleSidebar(true);
                els.closeSidebarBtn.onclick = () => toggleSidebar(false);
                els.sidebarOverlay.onclick = () => toggleSidebar(false);

                // New Chat
                els.newChatBtn.onclick = createNewChat;

                // Theme Toggle
                els.themeToggle.onclick = () => {
                    state.settings.darkMode = !state.settings.darkMode;
                    applyTheme(state.settings.darkMode);
                    saveData();
                };

                // Settings Modals
                function openSettings() {
                    els.settingApiKey.value = state.settings.apiKey;
                    els.settingModel.value = state.settings.model;
                    els.settingSystemPrompt.value = state.settings.systemPrompt;
                    
                    els.settingsModal.classList.remove('hidden');
                    els.settingsModal.classList.add('flex');
                    // Small delay for transition
                    setTimeout(() => {
                        els.settingsModal.classList.remove('opacity-0');
                        els.settingsModalContent.classList.remove('scale-95');
                        els.settingsModalContent.classList.add('scale-100');
                    }, 10);
                }

                function closeSettings() {
                    els.settingsModal.classList.add('opacity-0');
                    els.settingsModalContent.classList.remove('scale-100');
                    els.settingsModalContent.classList.add('scale-95');
                    setTimeout(() => {
                        els.settingsModal.classList.add('hidden');
                        els.settingsModal.classList.remove('flex');
                    }, 200);
                }

                els.settingsBtn.onclick = () => {
                    openSettings();
                    if (window.innerWidth < 768) toggleSidebar(false);
                };
                
                els.settingsCancelBtn.onclick = closeSettings;
                
                els.settingsSaveBtn.onclick = () => {
                    state.settings.apiKey = els.settingApiKey.value.trim();
                    state.settings.model = els.settingModel.value.trim() || DEFAULT_MODEL;
                    state.settings.systemPrompt = els.settingSystemPrompt.value.trim();
                    saveData();
                    closeSettings();
                };

                // Close modal on click outside
                els.settingsModal.addEventListener('mousedown', (e) => {
                    if (e.target === els.settingsModal) closeSettings();
                });

                // ==========================================
                // 8. INITIALIZATION
                // ==========================================
                function initApp() {
                    loadData();
                    renderSidebar();
                    renderMessages();
                    
                    // Hide Loader, Show App
                    els.loading.classList.add('opacity-0');
                    setTimeout(() => {
                        els.loading.classList.add('hidden');
                        els.app.classList.remove('hidden');
                        
                        // Force a tiny reflow before fading in app
                        void els.app.offsetWidth;
                        els.app.classList.remove('opacity-0');
                    }, 300);
                }

                // Run init when DOM is fully loaded/ready (though script is at bottom)
                initApp();

            } catch (error) {
                console.error("Initialization Error:", error);
                document.getElementById('loading').innerHTML = `
                    <div class="text-red-500 font-bold mb-2">Error Loading Application</div>
                    <div class="text-sm text-gray-600 max-w-md text-center">${error.message}</div>
                `;
            }
        })();
    </script>
</body>
</html>
