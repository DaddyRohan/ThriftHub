//
// SellView.swift
// ThriftHub
//
// Created by Rohan Khadka on 17/06/2025.
//

import SwiftUI
import PhotosUI
import UIKit
import Combine

struct SellView: View {
    @ObservedObject var productService: ProductService
    @State private var name = ""
    @State private var description = ""
    @State private var price = ""
    @State private var originalPrice = ""
    @State private var selectedCategory: Product.Category = .clothing
    @State private var selectedCondition: Product.Condition = .good
    @State private var location = ""
    @State private var selectedImages: [UIImage] = []
    @State private var isImagePickerPresented = false
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var isLoading = false
    @State private var cancellables = Set<AnyCancellable>()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Image Selection
                    imageSelectionSection
                    
                    // Form Fields
                    formFields
                    
                    // Submit Button
                    submitButton
                }
                .padding()
            }
            .navigationTitle("Sell Item")
            .navigationBarTitleDisplayMode(.inline)
            .background(Color.Thrift.backgroundFallback.edgesIgnoringSafeArea(.all))
            .alert(isPresented: $showingAlert) {
                Alert(title: Text("Notification"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
            }
            .sheet(isPresented: $isImagePickerPresented) {
                ImagePicker(selectedImages: $selectedImages, maxSelectionCount: 5)
            }
            .overlay {
                if isLoading {
                    Color.black.opacity(0.3)
                        .edgesIgnoringSafeArea(.all)
                        .overlay(
                            VStack {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(1.5)
                                
                                Text("Uploading your item...")
                                    .foregroundColor(.white)
                                    .padding(.top, 20)
                                    .font(.system(size: 16, weight: .medium))
                            }
                        )
                }
            }
        }
    }
    
    private var imageSelectionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Photos")
                .font(.system(size: 16, weight: .semibold))
            
            Text("Add up to 5 photos")
                .font(.system(size: 14))
                .foregroundColor(.gray)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    // Add image button
                    Button {
                        isImagePickerPresented = true
                    } label: {
                        VStack {
                            Image(systemName: "plus")
                                .font(.system(size: 24))
                                .foregroundColor(.Thrift.primaryFallback)
                            
                            Text("Add Photo")
                                .font(.system(size: 12))
                                .foregroundColor(.Thrift.primaryFallback)
                        }
                        .frame(width: 100, height: 100)
                        .background(Color.white)
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.Thrift.primaryFallback, lineWidth: 1)
                        )
                    }
                    
                    // Selected images
                    ForEach(selectedImages.indices, id: \.self) { index in
                        ZStack(alignment: .topTrailing) {
                            Image(uiImage: selectedImages[index])
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 100, height: 100)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            
                            Button {
                                selectedImages.remove(at: index)
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 18))
                                    .foregroundColor(.white)
                                    .background(Circle().fill(Color.black.opacity(0.6)))
                            }
                            .padding(4)
                        }
                    }
                }
            }
        }
    }
    
    private var formFields: some View {
        VStack(spacing: 16) {
            // Title
            formField(title: "Item Name", placeholder: "Enter the name of your item", text: $name)
            
            // Description
            VStack(alignment: .leading, spacing: 8) {
                Text("Description")
                    .font(.system(size: 16, weight: .semibold))
                
                TextEditor(text: $description)
                    .frame(minHeight: 100)
                    .padding(8)
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                    .overlay(
                        Group {
                            if description.isEmpty {
                                Text("Describe your item, including details about condition, size, brand, etc.")
                                    .padding(EdgeInsets(top: 14, leading: 12, bottom: 0, trailing: 0))
                                    .foregroundColor(.gray.opacity(0.8))
                                    .allowsHitTesting(false)
                            }
                        }
                    )
            }
            
            // Price and Original Price
            HStack(spacing: 12) {
                formField(
                    title: "Price (रू)",
                    placeholder: "0",
                    text: $price,
                    keyboardType: .numberPad
                )
                .frame(maxWidth: .infinity)
                
                formField(
                    title: "Original Price (रू, Optional)",
                    placeholder: "0",
                    text: $originalPrice,
                    keyboardType: .numberPad
                )
                .frame(maxWidth: .infinity)
            }
            
            // Category and Condition
            HStack(spacing: 12) {
                // Category
                VStack(alignment: .leading, spacing: 8) {
                    Text("Category")
                        .font(.system(size: 16, weight: .semibold))
                    
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(Product.Category.allCases, id: \.self) { category in
                            Text(category.rawValue).tag(category)
                        }
                    }
                    .pickerStyle(.menu)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                }
                .frame(maxWidth: .infinity)
                
                // Condition
                VStack(alignment: .leading, spacing: 8) {
                    Text("Condition")
                        .font(.system(size: 16, weight: .semibold))
                    
                    Picker("Condition", selection: $selectedCondition) {
                        ForEach(Product.Condition.allCases, id: \.self) { condition in
                            Text(condition.rawValue).tag(condition)
                        }
                    }
                    .pickerStyle(.menu)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                }
                .frame(maxWidth: .infinity)
            }
            
            // Location
            formField(title: "Location", placeholder: "Enter your location", text: $location)
        }
    }
    
    private var submitButton: some View {
        Button {
            submitListing()
        } label: {
            Text("List Item")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(formIsValid ? Color.Thrift.primaryFallback : Color.gray)
                )
                .padding(.vertical, 20)
        }
        .disabled(!formIsValid)
    }
    
    private var formIsValid: Bool {
        !name.isEmpty && 
        !description.isEmpty && 
        !price.isEmpty && 
        Double(price) != nil &&
        (originalPrice.isEmpty || Double(originalPrice) != nil) &&
        !location.isEmpty &&
        !selectedImages.isEmpty
    }
    
    private func submitListing() {
        guard formIsValid else { return }
        
        isLoading = true
        
        // In a real app, we'd upload images to a server and get URLs back
        // For now, we'll simulate it
        
        let imageURLs = selectedImages.enumerated().map { index, _ in
            "https://example.com/item_\(UUID().uuidString).jpg"
        }
        
        // Calculate sustainability score
        let originalPriceValue = Double(originalPrice) ?? (Double(price) ?? 0) * 1.5
        let sustainabilityScore = productService.calculateSustainabilityScore(
            category: selectedCategory, 
            originalPrice: originalPriceValue
        )
        
        // Create product object
        let newProduct = Product(
            id: UUID().uuidString,
            name: name,
            description: description,
            price: Double(price) ?? 0,
            originalPrice: Double(originalPrice),
            category: selectedCategory,
            condition: selectedCondition,
            images: imageURLs,
            seller: productService.mockSeller,  // In a real app, we'd use current user
            location: location,
            datePosted: Date(),
            isSold: false,
            sustainabilityScore: sustainabilityScore,
            isAuthenticated: false,
            isPromoted: false
        )
        
        // Upload product (simulated)
        productService.addProduct(product: newProduct)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { completion in
                    isLoading = false
                    if case .failure(let error) = completion {
                        alertMessage = "Failed to post product: \(error.localizedDescription)"
                        showingAlert = true
                    }
                },
                receiveValue: { _ in
                    // Reset form on success
                    selectedCategory = .clothing
                    selectedCondition = .good
                    location = ""
                    selectedImages = []
                    
                    alertMessage = "Your item has been listed successfully!"
                    showingAlert = true
                }
            )
            .store(in: &cancellables)
    }
    
    private func formField(title: String, placeholder: String, text: Binding<String>, keyboardType: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
            
            TextField(placeholder, text: text)
                .padding()
                .background(Color.white)
                .cornerRadius(8)
                .keyboardType(keyboardType)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
        }
    }
}

// Using UIImagePickerController instead of PHPicker for better compatibility
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImages: [UIImage]
    var maxSelectionCount: Int
    @Environment(\.presentationMode) var presentationMode
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        picker.allowsEditing = false
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage, 
               parent.selectedImages.count < parent.maxSelectionCount {
                parent.selectedImages.append(image)
            }
            parent.presentationMode.wrappedValue.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
} 
