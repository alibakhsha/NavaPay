//
//  HomeViewModel.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//

import SwiftUI
import Combine

class HomeViewModel: ObservableObject {
    @Published var showChargeSheet = false
    @Published var showInternetSheet = false
    @Published var showBillSheet = false
    @Published var showCardToCardSheet = false
    @Published var showTrafficSheet = false
    @Published var showCharitySheet = false
    
    // Actions
    func openChargeSheet() {
        showChargeSheet = true
    }
    
    func openInternetSheet() {
        showInternetSheet = true
    }
    
    func openBillSheet() {
        showBillSheet = true
    }
    
    func openCardToCardSheet() {
        showCardToCardSheet = true
    }
    
    func openTrafficSheet() {
        showTrafficSheet = true
    }
    
    func openCharitySheet() {
        showCharitySheet = true
    }
    
    // Close all sheets
    func closeAllSheets() {
        showChargeSheet = false
        showInternetSheet = false
        showBillSheet = false
        showCardToCardSheet = false
        showTrafficSheet = false
        showCharitySheet = false
    }
}
