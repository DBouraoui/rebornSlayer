// Système d'onglets pour les classes de personnages
document.addEventListener('DOMContentLoaded', function() {
    const classTabs = document.querySelectorAll('[data-tab]');
    const classContents = document.querySelectorAll('[data-content]');
    
    if (classTabs.length > 0) {
      classTabs.forEach(tab => {
        tab.addEventListener('click', function() {
          const target = this.dataset.tab;
          
          // Désactiver tous les onglets
          classTabs.forEach(tab => {
            tab.classList.remove('bg-purple-900', 'text-white');
            tab.classList.add('bg-gray-800', 'text-gray-300');
          });
          
          // Activer l'onglet sélectionné
          this.classList.remove('bg-gray-800', 'text-gray-300');
          this.classList.add('bg-purple-900', 'text-white');
          
          // Masquer tous les contenus
          classContents.forEach(content => {
            content.classList.add('hidden');
          });
          
          // Afficher le contenu correspondant
          document.querySelector(`[data-content="${target}"]`).classList.remove('hidden');
        });
      });
    }
  });