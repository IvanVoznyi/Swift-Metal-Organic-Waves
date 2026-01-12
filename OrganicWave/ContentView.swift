//
//  ContentView.swift
//  OrganicWave
//
//  Created by Ivan Voznyi on 1/9/26.
//

import SwiftUI

struct ContentView: View {
    let startDate = Date()
    
    var body: some View {
        VStack {
            TimelineView(.animation) { timeline in
                let time = timeline.date.timeIntervalSince(startDate)
                Rectangle()
                    .frame(width: 200, height: 200)
                    .visualEffect { content, proxy in
                        content
                            .colorEffect(
                                ShaderLibrary.default.organicWaves(
                                    .float2(proxy.size), // Argument 1: Resolution
                                    .float(time * 1.5),         // Argument 2: Time
                                    .color(Color(.pink).opacity(0.25)), // Front Color
                                    .color(Color(.pink).opacity(0.15)), // Back Color
                                    .float(0.00), // Softness
                                )
                            )
                    }.overlay {
                        StreakComponent(currentStreak: 14, goal: 15, completePercentege: 0.92)
                            .frame(width: 150, height: 150)
                            .background(.pink.opacity(0.35))
                            .clipShape(
                                Circle()
                            )
                            .background(
                                Circle()
                                    .fill(Color.white)
                                    .stroke(Color.white, lineWidth: 1)
                            )
                    }
                Rectangle()
                    .frame(width: 200, height: 200)
                    .visualEffect { content, proxy in
                        content
                            .colorEffect(
                                ShaderLibrary.default.organicWaves(
                                    .float2(proxy.size), // Argument 1: Resolution
                                    .float(time * 2.5),         // Argument 2: Time
                                    .color(Color(.red).opacity(0.25)), // Front Color
                                    .color(Color(.red).opacity(0.15)), // Back Color
                                    .float(0.00) // Softness
                                )
                            )
                    }.overlay {
                        StreakComponent(currentStreak: 18, goal: 25, completePercentege: 0.72)
                            .frame(width: 150, height: 150)
                            .background(.red.opacity(0.35))
                            .clipShape(
                                Circle()
                            )
                            .background(
                                Circle()
                                    .fill(Color.white)
                                    .stroke(Color.white, lineWidth: 1)
                            )
                    }
                Rectangle()
                    .frame(width: 200, height: 200)
                    .visualEffect { content, proxy in
                        content
                            .colorEffect(
                                ShaderLibrary.default.organicWaves(
                                    .float2(proxy.size), // Argument 1: Resolution
                                    .float(time * 5.5),         // Argument 2: Time
                                    .color(Color(red: 22/255, green: 30/255, blue: 84/255).opacity(0.25)), // Front Color
                                    .color(Color(red: 22/255, green: 30/255, blue: 84/255).opacity(0.15)), // Back Color
                                    .float(0.00) // Softness
                                )
                            )
                    }.overlay {
                        StreakComponent(currentStreak: 30, goal: 30, completePercentege: 2.0)
                            .frame(width: 150, height: 150)
                            .background(Color(red: 22/255, green: 30/255, blue: 84/255).opacity(0.45))
                            .clipShape(
                                Circle()
                            )
                            .background(
                                Circle()
                                    .fill(Color.white)
                                    .stroke(Color.white, lineWidth: 1)
                            )
                    }
            }
        }
    }
}

struct StreakComponent: View {
    var currentStreak: Int
    var goal: Int
    var completePercentege: CGFloat
    
    var body: some View {
        ZStack {
            Circle()

                .trim(from: 0.00, to: completePercentege)
                .stroke(
                    Color(red: 0.35, green: 0.28, blue: 0.28),
                    style: StrokeStyle(lineWidth: 4, lineCap: .round)
                )
                .rotationEffect(.degrees(90))
                .padding(5)
            
            VStack(spacing: 5) {
                HStack(alignment: .lastTextBaseline, spacing: 2) {
                    Text("\(currentStreak)")
                        .font(.system(size: 32, weight: .medium, design: .default))
                        .foregroundColor(.black)
                    
                    Text("/ \(goal)")
                        .font(.system(size: 18, weight: .regular, design: .default))
                        .foregroundColor(.gray)
                }
                
                Text("Day streak")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black.opacity(0.8))
            }
        }
    }
}

#Preview {
    ContentView()
}
