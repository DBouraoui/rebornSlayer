// Fonction pour ouvrir/fermer la modal
function toggleModal() {
    const modal = document.getElementById('questModal');
    modal.classList.toggle('hidden');
    
    // Empêcher le scroll du body quand la modal est ouverte
    if (!modal.classList.contains('hidden')) {
      document.body.style.overflow = 'hidden';
    } else {
      document.body.style.overflow = '';
    }
  }
  
  // Fonction pour changer d'onglet
  function switchToTab(tabId) {
    const tabBtn = document.getElementById(tabId);
    if (tabBtn) {
      tabBtn.click();
    }
  }
  
  // Initialisation des onglets de la modal
  function initModalTabs() {
    const modalTabButtons = document.querySelectorAll('.modal-tab-btn');
    const modalTabContents = document.querySelectorAll('.modal-tab-pane');
    const modalTabIndicator = document.querySelector('.modal-tab-indicator');
    
    function updateModalTabIndicator(activeTab) {
      const tabWidth = activeTab.offsetWidth;
      const tabLeft = activeTab.offsetLeft;
      modalTabIndicator.style.width = `${tabWidth}px`;
      modalTabIndicator.style.transform = `translateX(${tabLeft}px)`;
    }
    
    // Initialiser l'indicateur sur l'onglet actif
    const initialActiveTab = document.querySelector('.modal-tab-btn.active');
    if (initialActiveTab) {
      updateModalTabIndicator(initialActiveTab);
    }
    
    modalTabButtons.forEach(tab => {
      tab.addEventListener('click', function() {
        // Désactiver tous les onglets
        modalTabButtons.forEach(t => {
          t.classList.remove('active');
        });
        
        // Activer l'onglet cliqué
        this.classList.add('active');
        updateModalTabIndicator(this);
        
        // Afficher le contenu correspondant
        const target = this.getAttribute('data-target');
        modalTabContents.forEach(content => {
          content.classList.remove('active');
          content.classList.add('hidden');
        });
        
        const targetContent = document.getElementById(target);
        if (targetContent) {
          targetContent.classList.remove('hidden');
          targetContent.classList.add('active');
        }
      });
    });
  }
  
  // Initialisation des événements de fermeture
  function initModalEvents() {
    // Fermer la modal en cliquant en dehors
    const modal = document.getElementById('questModal');
    if (modal) {
      modal.addEventListener('click', function(e) {
        if (e.target === this) {
          toggleModal();
        }
      });
    }
    
    // Fermer la modal avec la touche Escape
    document.addEventListener('keydown', function(e) {
      if (e.key === 'Escape') {
        const modal = document.getElementById('questModal');
        if (modal && !modal.classList.contains('hidden')) {
          toggleModal();
        }
      }
    });
  }
  
  // Initialisation au chargement de la page
  document.addEventListener('DOMContentLoaded', function() {
    initModalTabs();
    initModalEvents();
    
    console.log('Quest Modal initialized successfully');
  });