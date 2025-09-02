//
//  PetEnums.swift
//  MiAuAu
//
//  Created by Francisco Juan on 28/08/25.
//

import Foundation

enum Specie: String, CaseIterable, Codable {
    case dog = "Cão"
    case cat = "Gato"
    case bird = "Pássaro"
    case rabbit = "Coelho"
    case hamster = "Hamster"
    case fish = "Peixe"
    case turtle = "Tartaruga"
    case other = "Outro"
}

enum Breed: String, CaseIterable, Codable {
    // Dogs
    case pinscher = "Pinscher"
    case poodle = "Poodle"
    case goldenRetriever = "Golden Retriever"
    case labradorRetriever = "Labrador Retriever"
    case bulldog = "Bulldog"
    case beagle = "Beagle"
    case chihuahua = "Chihuahua"
    case yorkshireTerrier = "Yorkshire Terrier"
    case rottweiler = "Rottweiler"
    case germanShepherd = "Pastor Alemão"
    case shihTzu = "Shih Tzu"
    case maltese = "Maltês"
    case boxer = "Boxer"
    case dachshund = "Dachshund"
    case borderCollie = "Border Collie"
    case husky = "Husky Siberiano"
    case pitbull = "Pitbull"
    case mixedDog = "SRD (Cão)"
    
    // Cats
    case persian = "Persa"
    case siamese = "Siamês"
    case maineCoon = "Maine Coon"
    case britishShorthair = "British Shorthair"
    case ragdoll = "Ragdoll"
    case bengal = "Bengal"
    case russianBlue = "Azul Russo"
    case scottishFold = "Scottish Fold"
    case sphynx = "Sphynx"
    case norwegianForest = "Floresta Norueguesa"
    case mixedCat = "SRD (Gato)"
    
    // Others
    case canary = "Canário"
    case parakeet = "Periquito"
    case cockatiel = "Calopsita"
    case goldfish = "Peixe Dourado"
    case betta = "Betta"
    case dwarf = "Anão"
    case redEared = "Tigre d'água"
    case unknown = "Não informado"
}

enum Gender: String, CaseIterable, Codable {
    case male = "Macho"
    case female = "Fêmea"
}

enum PetColor: String, CaseIterable, Codable {
    case black = "Preto"
    case white = "Branco"
    case brown = "Marrom"
    case gray = "Cinza"
    case golden = "Dourado"
    case cream = "Creme"
    case red = "Vermelho"
    case blue = "Azul"
    case silver = "Prata"
    case chocolate = "Chocolate"
    case caramel = "Caramelo"
    case mixed = "Misto"
    case tricolor = "Tricolor"
    case brindle = "Rajado"
    case spotted = "Pintado"
    case orange = "Laranja"
    case yellow = "Amarelo"
    case purple = "Roxo"
    case green = "Verde"
}
