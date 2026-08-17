//
//  ContentView.swift
//  UseCasesAppleWatch Watch App
//
//  Created by Micael Martins de Moura on 13/08/26.
//

import SwiftUI
import HealthKit

/// View responsável por solicitar acesso ao HealthKit e exibir
/// o batimento cardíaco mais recente do usuário.
@MainActor
struct BpmTracker: View {
    
    private let healthStore = HKHealthStore()
    @State private var BPM = 0
    @State private var animateHeart = false
    
    /// Tipo de dado do HealthKit utilizado para consultar a frequência cardíaca.
    private var heartRateType: HKQuantityType {
        HKQuantityType.quantityType(forIdentifier: .heartRate)!
    }
    
    /// Solicita autorização para ler os dados de frequência cardíaca.
    private func requestAuthorization() async {
        do {
            try await healthStore.requestAuthorization(
                toShare: [],
                read: [heartRateType]
            )
        } catch {
            print(error)
        }
    }
    
    /// Busca o registro mais recente de frequência cardíaca no HealthKit.
    ///
    /// - Parameter completion: Executado após a consulta ser concluída.
    private func readHeartRate(completion: (() -> Void)? = nil) {
        let query = HKSampleQuery(
            sampleType: heartRateType,
            predicate: nil,
            limit: 1,
            sortDescriptors: [
                NSSortDescriptor(
                    key: HKSampleSortIdentifierStartDate,
                    ascending: false
                )
            ]
        ) { _, samples, error in
            
            guard let sample = samples?.first as? HKQuantitySample else {
                print(error ?? "Nenhum batimento encontrado")
                completion?()
                return
            }
            
            let bpm = sample.quantity.doubleValue(
                for: HKUnit.count().unitDivided(by: .minute())
            )
            
            Task { @MainActor in
                self.BPM = Int(bpm)
                completion?()
            }
        }
        
        healthStore.execute(query)
    }
    
    /// Observa alterações nos dados de frequência cardíaca do HealthKit.
    private func startHeartRateObserver() {
        let query = HKObserverQuery(
            sampleType: heartRateType,
            predicate: nil
        ) { _, completionHandler, error in
            
            if let error {
                print(error)
                completionHandler()
                return
            }
            
            self.readHeartRate {
                completionHandler()
            }
        }
        
        healthStore.execute(query)
    }
    
    var body: some View {
        VStack {
            Image(systemName: "heart.fill")
                .symbolEffect(
                    .bounce.down.wholeSymbol,
                    value: animateHeart
                )
                .onChange(of: BPM) {
                    animateHeart.toggle()
                }
                .font(.system(size: 64))
                .foregroundStyle(Color.red)
                .padding(.bottom, 12)
            
            Text("\(BPM)")
                .font(.title)
                .bold()
        }
        .task {
            await requestAuthorization()
            readHeartRate()
            startHeartRateObserver()
        }
    }
}

#Preview {
    BpmTracker()
}

// Conclusão:
// Este projeto foi desenvolvido com apoio da IA e não contempla o que eu planejava inicialmente.
// Realizarei outro estudo de caso para concluir o projeto.
