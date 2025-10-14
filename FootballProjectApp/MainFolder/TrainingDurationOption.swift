//
//  AddTraining.swift
//  FootballTrainer
//
//  Created by D K on 02.06.2025.
//

import Foundation
import SwiftUI

struct TrainingDurationOption: Identifiable, Hashable {
    let id = UUID()
    let minutes: Int
    var displayText: String { "\(minutes) minutes" }
}

let commonTrainingDurations: [TrainingDurationOption] = [
    TrainingDurationOption(minutes: 30),
    TrainingDurationOption(minutes: 45),
    TrainingDurationOption(minutes: 60),
    TrainingDurationOption(minutes: 75),
    TrainingDurationOption(minutes: 90),
    TrainingDurationOption(minutes: 120)
]

import SwiftUI

@available(iOS 15.0, *)
struct AddTrainingView: View {
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedDate: Date
    
    @State private var trainingTitle: String = ""
    @State private var selectedTime: Date
    @State private var selectedDuration: TrainingDurationOption = commonTrainingDurations[2]
    
    @State private var showingDatePickerSheet: Bool = false
    @State private var showingTimePickerSheet: Bool = false

    init(initialDate: Date? = nil) {
        let dateToUse = initialDate ?? Date()
        _selectedDate = State(initialValue: dateToUse)
        _selectedTime = State(initialValue: Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: dateToUse) ?? dateToUse)
    }
    
    private var mainDateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter
    }
    
    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter
    }

    private var keyWindowSafeAreaInsets: EdgeInsets {
        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        return scene?.windows.first?.safeAreaInsets.swiftUI ?? EdgeInsets()
    }

    var body: some View {
        ZStack {
            Color.appBackgroundDark.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                customNavigationBar()
                    .padding(.bottom, 25)

                ScrollView {
                    VStack(alignment: .leading, spacing: 25) {
                        datePickerFieldSection()

                        inputFieldSection(
                            title: "Training Title",
                            iconName: "pencil.line",
                            placeholder: "Enter training title",
                            text: $trainingTitle
                        )
                        timePickerFieldSection()
                        durationPickerSection()
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                }
                .clipped()

                saveButton()
                    .padding(.horizontal, 20)
                    .padding(.bottom, keyWindowSafeAreaInsets.bottom > 0 ? keyWindowSafeAreaInsets.bottom : 20)
                    .padding(.top, 10)
                    .opacity(trainingTitle.isEmpty ? 0.5 : 1)
            }
            .foregroundColor(.appTextWhite)
        }
        .sheet(isPresented: $showingDatePickerSheet) {
            if #available(iOS 16.0, *) {
                VStack {
                    Text("Select Date")
                        .font(.headline)
                        .padding()
                    DatePicker(
                        "Training Date",
                        selection: $selectedDate,
                        displayedComponents: .date
                    )
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    // .colorInvert()
                    .background(Color.appBackgroundDark.opacity(0.9))
                    .cornerRadius(12)
                    .padding()
                    .accentColor(.appBlueAccent)
                    .preferredColorScheme(.dark)
                    
                    Button("Done") {
                        let calendar = Calendar.current
                        let timeComponents = calendar.dateComponents([.hour, .minute], from: selectedTime)
                        if let newSelectedTime = calendar.date(bySettingHour: timeComponents.hour ?? 9,
                                                               minute: timeComponents.minute ?? 0,
                                                               second: 0,
                                                               of: selectedDate) {
                            selectedTime = newSelectedTime
                        }
                        showingDatePickerSheet = false
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.appBlueAccent)
                    .foregroundColor(.appButtonText)
                    .cornerRadius(10)
                    .padding(.horizontal)
                    
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.appBackgroundDark.edgesIgnoringSafeArea(.all))
                .presentationDetents([.height(550)])
            } else {
                // Fallback on earlier versions
            }
        }
        .sheet(isPresented: $showingTimePickerSheet) {
            if #available(iOS 16.0, *) {
                VStack {
                    Text("Select Time")
                        .font(.headline)
                        .padding()
                    DatePicker(
                        "Training Time",
                        selection: $selectedTime,
                        displayedComponents: .hourAndMinute
                    )
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    // .colorInvert()
                    .background(Color.appBackgroundDark.opacity(0.9))
                    .cornerRadius(12)
                    .padding()
                    
                    Button("Done") {
                        let calendar = Calendar.current
                        let timeComponents = calendar.dateComponents([.hour, .minute], from: selectedTime)
                        if let newSelectedTimeWithCorrectDate = calendar.date(bySettingHour: timeComponents.hour ?? 9,
                                                                              minute: timeComponents.minute ?? 0,
                                                                              second: 0,
                                                                              of: selectedDate) {
                            selectedTime = newSelectedTimeWithCorrectDate
                        }
                        showingTimePickerSheet = false
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.appBlueAccent)
                    .foregroundColor(.appButtonText)
                    .cornerRadius(10)
                    .padding(.horizontal)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.appBackgroundDark.edgesIgnoringSafeArea(.all))
                .presentationDetents([.height(400)])
            } else {
                // Fallback on earlier versions
            }
        }
    }

    @ViewBuilder
    private func customNavigationBar() -> some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "arrow.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.appTextWhite)
            }
            Spacer()
            Text("Add Training")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.appTextWhite)
            Spacer()
            Image(systemName: "arrow.left").opacity(0)
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .frame(height: 56)
    }
    
    @ViewBuilder
    private func datePickerFieldSection() -> some View {
        VStack(alignment: .leading, spacing: 0) {
            inputFieldLabel(title: "Date")
            
            Button(action: {
                showingDatePickerSheet = true
            }) {
                inputFieldContainer {
                    HStack(spacing: 10) {
                        Image(systemName: "calendar")
                            .foregroundColor(Color.appTextFieldPlaceholder)
                        Text(mainDateFormatter.string(from: selectedDate))
                            .foregroundColor(.appTextWhite)
                        Spacer()
                        Image(systemName: "chevron.down")
                            .foregroundColor(.appPickerChevron)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    @ViewBuilder
    private func inputFieldLabel(title: String) -> some View {
        Text(title)
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(.appSectionHeaderText)
            .padding(.bottom, 8)
    }

    @ViewBuilder
    private func inputFieldContainer<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
            .background(Color.appTextFieldBackground)
            .cornerRadius(8)
    }
    
    @ViewBuilder
    private func inputFieldSection(title: String, iconName: String, placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            inputFieldLabel(title: title)
            inputFieldContainer {
                HStack(spacing: 10) {
                    Image(systemName: iconName)
                        .foregroundColor(Color.appTextFieldPlaceholder)
                    TextField("", text: text, prompt: Text(placeholder).foregroundColor(.appTextFieldPlaceholder))
                        .foregroundColor(.appTextWhite)
                }
            }
        }
    }

    @ViewBuilder
    private func timePickerFieldSection() -> some View {
        VStack(alignment: .leading, spacing: 0) {
            inputFieldLabel(title: "Time")
            Button(action: {
                showingTimePickerSheet = true
            }) {
                inputFieldContainer {
                    HStack(spacing: 10) {
                        Image(systemName: "clock")
                            .foregroundColor(Color.appTextFieldPlaceholder)
                        Text(timeFormatter.string(from: selectedTime))
                            .foregroundColor(.appTextWhite)
                        Spacer()
                        Image(systemName: "chevron.down")
                            .foregroundColor(.appPickerChevron)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }
    
    @ViewBuilder
    private func durationPickerSection() -> some View {
        VStack(alignment: .leading, spacing: 0) {
            inputFieldLabel(title: "Duration (minutes)")
            inputFieldContainer {
                HStack(spacing: 10) {
                    Image(systemName: "hourglass")
                        .foregroundColor(Color.appTextFieldPlaceholder)
                    Picker("Duration", selection: $selectedDuration) {
                        ForEach(commonTrainingDurations) { duration in
                            Text(duration.displayText).tag(duration)
                        }
                    }
                    .pickerStyle(.menu)
                    .accentColor(.appTextWhite)
                    .padding(.leading, -8)
                    Spacer()
                }
            }
        }
    }

    @ViewBuilder
    private func saveButton() -> some View {
        Button {
            guard !trainingTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                print("Training title cannot be empty.")
                return
            }

            let success = RealmManager.shared.addTraining(
                title: trainingTitle.trimmingCharacters(in: .whitespacesAndNewlines),
                trainingDate: self.selectedDate,
                selectedTime: self.selectedTime,
                durationMinutes: selectedDuration.minutes
            )

            if success {
                print("Training saved successfully via RealmManager for date: \(mainDateFormatter.string(from: self.selectedDate))!")
                dismiss()
            } else {
                print("Failed to save training via RealmManager.")
            }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "tray.and.arrow.down.fill")
                Text("Save Training")
            }
            .font(.system(size: 17, weight: .semibold))
            .foregroundColor(.appButtonText)
            .frame(height: 52)
            .frame(maxWidth: .infinity)
            .background(Color.appBlueAccent)
            .cornerRadius(12)
        }
    }
}
