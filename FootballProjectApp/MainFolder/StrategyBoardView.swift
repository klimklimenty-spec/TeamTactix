//
//  StrategyBoardView.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import Foundation
import SwiftUI

struct StrategyBoardView: View {
    @State private var tokens: [StrategyToken] = []
    @State private var fieldRenderedSize: CGSize = .zero
    
    @State private var showingAddTokenSheet = false
    
    private let fieldImageName = "football_field_image"
    private let topBarHeight: CGFloat = 56
    
    private var keyWindowSafeAreaInsets: EdgeInsets {
        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        return scene?.windows.first?.safeAreaInsets.swiftUI ?? EdgeInsets()
    }
    
    private func createDefaultBallToken(fieldSize: CGSize) -> StrategyToken {
        let initialPosition = CGPoint(x: fieldSize.width / 2, y: fieldSize.height / 2)
        return StrategyToken(isBall: true, position: initialPosition)
    }

    var body: some View {
        ZStack {
            Color.appBackgroundDark.ignoresSafeArea()

            VStack(spacing: 0) {
                strategyBoardHeader()
                    .padding(.bottom, 15)

                GeometryReader { geometryProxy in
                    ZStack {
                        Image(fieldImageName)
                            .resizable()
                            .scaledToFit()
                            .padding(10)
                            .background(GeometryReader { imageGeo in
                                Color.clear
                                    .onAppear {
                                        updateFieldRenderedSize(imageGeo.size)
                                        if tokens.first(where: { $0.isBall }) == nil && imageGeo.size != .zero {
                                            tokens.append(createDefaultBallToken(fieldSize: imageGeo.size))
                                        }
                                    }
                                    .onChange(of: imageGeo.size) { newSize in
                                        updateFieldRenderedSize(newSize)
                                        if let ballIndex = tokens.firstIndex(where: { $0.isBall }) {
                                            tokens[ballIndex].position = CGPoint(x: newSize.width / 2, y: newSize.height / 2)
                                        } else if newSize != .zero {
                                            tokens.append(createDefaultBallToken(fieldSize: newSize))
                                        }
                                    }
                            })
                            .overlay(
                                Group {
                                    if fieldRenderedSize != .zero {
                                        ZStack {
                                            ForEach($tokens) { $tokenData in
                                                DraggableStrategyTokenView(token: $tokenData, fieldBounds: fieldRenderedSize)
                                            }
                                        }
                                        .frame(width: fieldRenderedSize.width, height: fieldRenderedSize.height)
                                    }
                                }
                            )
                            .frame(width: geometryProxy.size.width, height: geometryProxy.size.height)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .cornerRadius(16)
                    .clipped()
                }
                .padding(.horizontal, 15)
                .padding(.bottom, keyWindowSafeAreaInsets.bottom > 0 ? keyWindowSafeAreaInsets.bottom + 5 : 20)
                .padding(.bottom, 50)
            }
        }
        .sheet(isPresented: $showingAddTokenSheet) {
            if #available(iOS 15.0, *) {
                AddStrategyTokenView { number, color in
                    guard fieldRenderedSize != .zero else { return }
                    let initialPosition = CGPoint(x: fieldRenderedSize.width / 2, y: fieldRenderedSize.height * 0.25)
                    let newToken = StrategyToken(numberText: number, position: initialPosition, color: color)
                    tokens.append(newToken)
                }
            } else {
                // Fallback on earlier versions
            }
        }
    }
    
   
    
    @ViewBuilder
    private func strategyBoardHeader() -> some View {
        HStack {
            
            Text("Strategy Board")
                .font(.system(size: 28, weight: .bold)) // Размер как на скрине
                .foregroundColor(.appTextWhite)
            
            Spacer()
            
            Button {
                showingAddTokenSheet = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.appStrategyButtonForeground)
                    .padding(10)
                    .background(Circle().fill(Color.appStrategyButtonBackground))
            }
            
            Button {
                tokens.removeAll(where: { !$0.isBall })
                if let ballIndex = tokens.firstIndex(where: { $0.isBall }), fieldRenderedSize != .zero {
                    tokens[ballIndex].position = CGPoint(x: fieldRenderedSize.width / 2, y: fieldRenderedSize.height / 2)
                } else if fieldRenderedSize != .zero {
                     tokens.append(createDefaultBallToken(fieldSize: fieldRenderedSize))
                }
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.appStrategyClearButtonForeground)
                    .padding(10)
                    .background(Circle().fill(Color.appStrategyClearButtonBackground))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .frame(height: topBarHeight)
    }

    private func updateFieldRenderedSize(_ newSize: CGSize) {
        guard newSize != .zero, fieldRenderedSize != newSize else { return }
        print("Updating fieldRenderedSize to: \(newSize)")
        fieldRenderedSize = newSize
    }
}

// MARK: - Preview
struct StrategyBoardView_Previews: PreviewProvider {
    static var previews: some View {
        StrategyBoardView()
            .preferredColorScheme(.dark)
    }
}
