import Foundation

struct GalleryImage: Identifiable {
    let id = UUID()
    let imageName: String
    let category: String
}

let galleryImages = [
    // Wald & Moos
    GalleryImage(imageName: "Wald & Moos1", category: "Wald & Moos"),
    GalleryImage(imageName: "Wald & Moos2", category: "Wald & Moos"),
    GalleryImage(imageName: "Wald & Moos3", category: "Wald & Moos"),
    GalleryImage(imageName: "Wald & Moos4", category: "Wald & Moos"),
    
    // Sommer & Strand
    GalleryImage(imageName: "Sommer & Strand1", category: "Sommer & Strand"),
    GalleryImage(imageName: "Sommer & Strand2", category: "Sommer & Strand"),
    GalleryImage(imageName: "Sommer & Strand3", category: "Sommer & Strand"),
    GalleryImage(imageName: "Sommer & Strand4", category: "Sommer & Strand"),
    
    // Nacht & Sterne
    GalleryImage(imageName: "Nacht & Sterne1", category: "Nacht & Sterne"),
    GalleryImage(imageName: "Nacht & Sterne2", category: "Nacht & Sterne"),
    GalleryImage(imageName: "Nacht & Sterne3", category: "Nacht & Sterne"),
    GalleryImage(imageName: "Nacht & Sterne4", category: "Nacht & Sterne")
]
