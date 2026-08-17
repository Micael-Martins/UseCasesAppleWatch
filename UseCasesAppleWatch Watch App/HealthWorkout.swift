//
//  HealthWorkout.swift
//  UseCasesAppleWatch Watch App
//
//  Created by Micael Martins de Moura on 17/08/26.
//

import SwiftUI
import HealthKit
import WorkoutKit

struct HealthWorkout: View {
    
    // MARK: - HealthKit
    
    /// Ponto de entrada para acessar os dados do HealthKit.
    private let healthStore = HKHealthStore()
    
    @State private var bpm = 0
    @State private var animateHeart = false
    
    // MARK: - Workout
    
    /*
     HKWorkoutSession representa o Workout em execução.
     
     HKLiveWorkoutBuilder é responsável por coletar e construir
     os dados produzidos durante essa sessão em tempo real.
    */
    @State private var workoutSession: HKWorkoutSession?
    @State private var workoutBuilder: HKLiveWorkoutBuilder?
    @State private var workoutDelegate: WorkoutDelegate?
    
    
    /// Define as características do Workout que será iniciado.
    private var workoutConfiguration: HKWorkoutConfiguration {
        let configuration = HKWorkoutConfiguration()
        
        configuration.activityType = .other
        configuration.locationType = .unknown
        
        return configuration
    }
    
    
    /// Tipo de dado do HealthKit utilizado para frequência cardíaca.
    private var heartRateType: HKQuantityType {
        HKQuantityType.quantityType(
            forIdentifier: .heartRate
        )!
    }
    
    
    // MARK: - Authorization
    
    /*
     O HealthKit separa autorização de leitura e escrita.
     
     toShare → dados que o app pode salvar no HealthKit.
     read    → dados que o app pode ler do HealthKit.
     
     A autorização é solicitada ao usuário pelo sistema.
     O aplicativo nunca deve presumir que possui acesso aos dados.
    */
    private func requestAuthorization() async {
        do {
            try await healthStore.requestAuthorization(
                toShare: [
                    HKQuantityType.workoutType()
                ],
                read: [
                    heartRateType
                ]
            )
        } catch {
            print(error)
        }
    }
    
    
    // MARK: - Start Workout
    
    private func startWorkout() {
        do {
            let session = try HKWorkoutSession(
                healthStore: healthStore,
                configuration: workoutConfiguration
            )
            
            /*
             O Builder pertence à sessão e é responsável por
             receber os dados produzidos durante o Workout.
            */
            let builder = session.associatedWorkoutBuilder()
            
            let delegate = WorkoutDelegate()
            
            builder.delegate = delegate
            
            /*
             A DataSource informa ao Builder como obter os dados
             em tempo real durante o Workout.
             
             Neste caso, o HealthKit fornecerá automaticamente
             os dados compatíveis com a configuração da sessão.
            */
            builder.dataSource = HKLiveWorkoutDataSource(
                healthStore: healthStore,
                workoutConfiguration: workoutConfiguration
            )
            
            workoutSession = session
            workoutBuilder = builder
            workoutDelegate = delegate
            
            delegate.onHeartRateUpdate = { bpm in
                self.bpm = bpm
            }
            
            let startDate = Date()
            
            session.startActivity(with: startDate)
            
            /*
             startActivity inicia a sessão do Workout.
             
             beginCollection inicia a coleta dos dados pelo Builder.
             
             São responsabilidades diferentes:
             
             Session  → controla o estado do Workout
             Builder  → coleta/constrói os dados
            */
            builder.beginCollection(withStart: startDate) { success, error in
                if let error = error {
                    print(error)
                }
            }
            
        } catch {
            print(error)
        }
    }
    
    
    // MARK: - Workout Delegate
    
    
    //O Delegate recebe atualizações do HKLiveWorkoutBuilder.
    
    final class WorkoutDelegate: NSObject, HKLiveWorkoutBuilderDelegate {
        
        var onHeartRateUpdate: ((Int) -> Void)?
        
        func workoutBuilderDidCollectEvent(
            _ workoutBuilder: HKLiveWorkoutBuilder
        ) {
        }
        
        /*
         É chamado quando o Builder recebe novos dados.
         
         collectedTypes informa quais tipos de dados foram
         atualizados naquele momento.
        */
        func workoutBuilder(
            _ workoutBuilder: HKLiveWorkoutBuilder,
            didCollectDataOf collectedTypes: Set<HKSampleType>
        ) {
            
            /*
             HKStatistics representa estatísticas calculadas
             pelo HealthKit para determinado tipo de dado.
             
             Aqui buscamos as estatísticas da frequência cardíaca
             acumuladas durante o Workout.
            */
            guard let statistics = workoutBuilder.statistics(
                for: HKQuantityType.quantityType(
                    forIdentifier: .heartRate
                )!
            ) else {
                return
            }
            
            /*
             HKQuantity representa o valor acompanhado de sua unidade.
             
             Como queremos BPM, solicitamos o valor em:
             
             count / minute
            */
            guard let quantity = statistics.mostRecentQuantity() else {
                return
            }
            
            let bpm = quantity.doubleValue(
                for: HKUnit.count().unitDivided(
                    by: .minute()
                )
            )
            
            onHeartRateUpdate?(Int(bpm))
        }
    }
    
    
    // MARK: - View
    
    var body: some View {
        VStack {
            Image(systemName: "heart.fill")
                .symbolEffect(
                    .bounce.down.wholeSymbol,
                    value: animateHeart
                )
                .onChange(of: bpm) {
                    animateHeart.toggle()
                }
                .font(.system(size: 64))
                .foregroundStyle(.red)
                .padding(.bottom, 12)
            
            Text("\(bpm)")
                .font(.title)
                .bold()
        }
        .task {
            await requestAuthorization()
            startWorkout()
        }
    }
}

#Preview {
    HealthWorkout()
}
