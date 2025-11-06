//
//  AlarmkitWidgetBundle.swift
//  AlarmkitWidget
//
//  Created by Jubaer Ahmed Faysal on 6/11/25.
//

import WidgetKit
import SwiftUI

@available(iOS 26.0, *)
@main
struct AlarmLiveActivityBundle: WidgetBundle {
  @WidgetBundleBuilder
  var body: some Widget {
    AlarmkitLiveActivity()
  }
}
