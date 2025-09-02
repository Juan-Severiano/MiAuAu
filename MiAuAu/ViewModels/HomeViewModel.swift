//
//  HomeViewModel.swift
//  MiAuAu
//
//  Created by Francisco Juan on 28/08/25.
//

import SwiftUI

@MainActor
class HomeViewModel: ObservableObject {
    @Published var isCreatingNewPet: Bool = false
    @Published var isCreatingNewMemory: Bool = false
    
    func presentCreateNewPet() {
        isCreatingNewPet = true
    }
    
    func presentCreateNewMemory() {
        isCreatingNewMemory = true
    }
}
