//
//  TextFieldInputBinder.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 29/05/2025.
//  Copyright © 2025 DATA MOTION PTE. LTD. All rights reserved.
//


import UIKit

final class TextFieldInputBinder: NSObject {
    
    private static var pickerModels: [UIPickerView: PickerModel] = [:]
    
    static func bindDatePicker(
        to textField: UITextField,
        minDate: Date? = nil,
        maxDate: Date? = nil,
        defaultDate: Date = Date(),
        dateChanged: @escaping (Date) -> Void
    ) {
        let picker = UIDatePicker()
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .wheels
        picker.minimumDate = minDate
        picker.maximumDate = maxDate
        picker.date = defaultDate

        textField.inputView = picker
        textField.inputAccessoryView = makeToolbar(for: textField) {
            dateChanged(picker.date)
        }
        
        let action = UIAction { _ in
            dateChanged(picker.date)
        }
        picker.addAction(action, for: .valueChanged)
    }

    static func bindPicker(
        to textField: UITextField,
        items: [String],
        selected: @escaping (Int) -> Void,
        defaultIndex: Int? = nil
    ) {
        let picker = UIPickerView()
        let model = PickerModel(items: items, selected: selected)
        picker.dataSource = model
        picker.delegate = model

        textField.inputView = picker
        if let defaultIndex, !items.isEmpty, defaultIndex < items.count {
            picker.selectRow(defaultIndex, inComponent: 0, animated: false)
        }
        textField.inputAccessoryView = makeToolbar(for: textField) {
            let selectedRow = picker.selectedRow(inComponent: 0)
            model.selected(selectedRow)
        }
        pickerModels[picker] = model
    }

    private static func makeToolbar(for textField: UITextField, onDone: (() -> Void)? = nil) -> UIToolbar {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let done = UIBarButtonItem(barButtonSystemItem: .done, target: nil, action: nil)
        done.primaryAction = UIAction { _ in
            textField.resignFirstResponder()
            onDone?()
        }
        toolbar.setItems([UIBarButtonItem.flexibleSpace(), done], animated: false)
        return toolbar
    }

    private class PickerModel: NSObject, UIPickerViewDataSource, UIPickerViewDelegate {
        let items: [String]
        let selected: (Int) -> Void

        init(items: [String], selected: @escaping (Int) -> Void) {
            self.items = items
            self.selected = selected
        }

        func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }
        func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int { items.count }
        func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
            items[row]
        }

        func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
            selected(row)
        }
    }
}
