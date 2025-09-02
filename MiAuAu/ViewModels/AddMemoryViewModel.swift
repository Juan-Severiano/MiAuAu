//
//  AddMemoryViewModel.swift
//  MiAuAu
//
//  Created by Francisco Juan on 28/08/25.
//


import SwiftUI
import Foundation

class AddMemoryViewModel: ObservableObject {
    @Published var title = ""
    @Published var content = ""
    @Published var selectedImage: UIImage?
    @Published var showingError = false
    @Published var errorMessage = ""
    
    var isFormValid: Bool {
        !title.isEmpty && !content.isEmpty && selectedImage != nil
    }
    
    func showError(_ message: String) {
        errorMessage = message
        showingError = true
    }
    
    func reset() {
        title = ""
        content = ""
        selectedImage = nil
        showingError = false
        errorMessage = ""
    }
}
