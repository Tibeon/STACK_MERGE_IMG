import os
import numpy as np
import tifffile as tiff
from pathlib import Path

def process_directory(input_dir, output_dir):
    """
    Traite un sous-répertoire pour créer les stacks et les fusions des canaux.
    """
    print(f"Traitement du répertoire: {input_dir}")
    
    # Trouver tous les fichiers SIRo et GFPo
    sir_files = []
    gfp_files = []
    
    for file in Path(input_dir).glob('*'):
        if file.is_file():
            if file.name.endswith(('SIRo.tif', 'SIRo.tiff')):
                sir_files.append(str(file))
            elif file.name.endswith(('GFPo.tif', 'GFPo.tiff')):
                gfp_files.append(str(file))
    
    # Vérifier que nous avons les fichiers nécessaires
    if not sir_files or not gfp_files:
        print(f"Erreur: Pas assez de fichiers dans {input_dir}")
        return
    
    # Vérifier que nous avons le même nombre de fichiers pour chaque canal
    if len(sir_files) != len(gfp_files):
        print(f"Erreur: Le nombre de fichiers SIRo et GFPo ne correspond pas dans {input_dir}")
        return
    
    # Trier les fichiers par temps (2e groupe de 5 chiffres)
    def extract_time(filename):
        return filename[6:11]
    
    sir_files.sort(key=extract_time)
    gfp_files.sort(key=extract_time)
    
    # Fusionner les canaux
    merged_stack = []
    for sir_file, gfp_file in zip(sir_files, gfp_files):
        # Lire les images
        sir_img = tiff.imread(sir_file)
        gfp_img = tiff.imread(gfp_file)
        
        # Créer une image RGB avec SIR en rouge et GFP en vert
        # Convertir les images en 8 bits et forcer le format RGB
        # Le canal SIR sera en rouge (canal 2)
        # Le canal GFP sera en vert (canal 1)
        # Le canal bleu sera noir (canal 0)
        
        # Convertir les images en 8 bits (0-255)
        sir_img_8bit = (sir_img / sir_img.max() * 255).astype(np.uint8)
        gfp_img_8bit = (gfp_img / gfp_img.max() * 255).astype(np.uint8)
        
        # Créer une image RGB 8 bits avec les canaux corrects
        rgb_img = np.zeros((sir_img.shape[0], sir_img.shape[1], 3), dtype=np.uint8)
        rgb_img[:, :, 0] = sir_img_8bit  # Canal bleu = SIR
        rgb_img[:, :, 1] = gfp_img_8bit  # Canal vert = GFP
        rgb_img[:, :, 2] = 0  # Canal rouge = 0
        
        merged_stack.append(rgb_img)
    
    # Sauvegarder la stack fusionnée en format RGB 8 bits
    output_path = Path(output_dir) / f"{input_dir.name}_merge_stack.tif"
    
    # Convertir la liste de tableaux en un seul tableau numpy
    merged_array = np.stack(merged_stack, axis=0)
    
    # Sauvegarder avec les paramètres corrects
    tiff.imwrite(str(output_path), merged_array, photometric='rgb', bitspersample=8, dtype=np.uint8)
    
    print(f"Terminé pour {input_dir}")

def process_subdirectories(root_dir, output_dir):
    """
    Parcourt récursivement les sous-répertoires et traite chaque sous-répertoire.
    """
    for subdir in Path(root_dir).iterdir():
        if subdir.is_dir():
            process_directory(subdir, output_dir)

def main():
    """
    Fonction principale qui demande les répertoires et démarre le traitement.
    """
    print("=== Début du traitement ===")
    
    # Demander le répertoire d'entrée
    input_dir = input("Entrez le chemin du répertoire d'entrée: ")
    if not os.path.exists(input_dir):
        print("Répertoire d'entrée invalide")
        return
    
    # Demander le répertoire de sortie
    output_dir = input("Entrez le chemin du répertoire de sortie: ")
    if not os.path.exists(output_dir):
        print("Répertoire de sortie invalide")
        return
    
    print(f"Répertoire d'entrée: {input_dir}")
    print(f"Répertoire de sortie: {output_dir}")
    
    # Démarrer le traitement
    process_subdirectories(input_dir, output_dir)
    print("=== Fin du traitement ===")

if __name__ == "__main__":
    main()
