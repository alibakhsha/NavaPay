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
    
    @Published var selectedBillCommand:  VoiceCommand?
    @Published var billSheetId = UUID()
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupVoiceCommandListeners()
    }
    
    private func setupVoiceCommandListeners() {
        NotificationCenter.default.publisher(for: . openChargeSheet)
            .sink { [weak self] _ in
                DispatchQueue.main.async {
                    print("📱 Opening Charge Sheet from notification")
                    self?.openChargeSheet()
                }
            }
            .store(in: &cancellables)
        
        NotificationCenter.default.publisher(for: .openInternetSheet)
            .sink { [weak self] _ in
                DispatchQueue.main.async {
                    print("🌐 Opening Internet Sheet from notification")
                    self?.openInternetSheet()
                }
            }
            .store(in: &cancellables)
        
        NotificationCenter.default.publisher(for: .openCardToCardSheet)
            .sink { [weak self] _ in
                DispatchQueue.main.async {
                    print("💳 Opening Card to Card Sheet from notification")
                    self?.openCardToCardSheet()
                }
            }
            .store(in: &cancellables)
        
        NotificationCenter.default.publisher(for: .openBillSheet)
            .compactMap { $0.userInfo?["command"] as?  VoiceCommand }
            . sink { [weak self] command in
                DispatchQueue.main.async {
                    print("🧾 Opening Bill Sheet from notification - Type: \(command.localizedTitle)")
                    self?.openBillSheet(with: command)
                }
            }
            .store(in: &cancellables)
        
        NotificationCenter.default.publisher(for: .closeAllSheets)
            .sink { [weak self] _ in
                DispatchQueue.main.async {
                    print("🚪 Closing all sheets from voice command")
                    self?.closeAllSheets()
                }
            }
            .store(in: &cancellables)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        cancellables.removeAll()
    }
    
    func openChargeSheet() {
        print("📱 Opening Charge Sheet")
        closeAllSheets()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.showChargeSheet = true
        }
    }
    
    func openInternetSheet() {
        print("🌐 Opening Internet Sheet")
        closeAllSheets()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.showInternetSheet = true
        }
    }
    
    func openBillSheet(with command: VoiceCommand?  = nil) {
        print("🧾 Opening Bill Sheet - Type: \(command?.localizedTitle ?? "عمومی")")
        
        let savedCommand = command
        
        closeAllSheetsExceptBillCommand()
        
        selectedBillCommand = savedCommand
        
        billSheetId = UUID()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            print("✅ Setting selectedBillCommand:  \(savedCommand?.localizedTitle ?? "nil")")
            self?.showBillSheet = true
        }
    }
    
    func openCardToCardSheet() {
        print("💳 Opening Card to Card Sheet")
        closeAllSheets()
        
        DispatchQueue.main.asyncAfter(deadline: . now() + 0.3) { [weak self] in
            self?.showCardToCardSheet = true
        }
    }
    
    func openTrafficSheet() {
        print("🚗 Opening Traffic Sheet")
        closeAllSheets()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.showTrafficSheet = true
        }
    }
    
    func openCharitySheet() {
        print("❤️ Opening Charity Sheet")
        closeAllSheets()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.showCharitySheet = true
        }
    }
    
    private func closeAllSheetsExceptBillCommand() {
        print("🚪 Closing all sheets (preserving bill command)")
        showChargeSheet = false
        showInternetSheet = false
        showBillSheet = false
        showCardToCardSheet = false
        showTrafficSheet = false
        showCharitySheet = false
    }
    
    func closeAllSheets() {
        print("🚪 Closing all sheets")
        showChargeSheet = false
        showInternetSheet = false
        showBillSheet = false
        showCardToCardSheet = false
        showTrafficSheet = false
        showCharitySheet = false
        selectedBillCommand = nil
    }
}
