//
//  AZDialogViewController.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 11/07/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import UIKit

public typealias ActionHandler = ((AZDialogViewController)->(Void))

public struct DialogDefaults {

    /// The spaving ratio between the items in the stack (vertically) in respect to the height of the device.
    public static var spacingRatio: CGFloat = 0.012

    /// The font size of the title in respect to the device height.
    public static var titleFontSizeRatio: CGFloat = 0.0275

    /// The font size of the message in respect to the device height.
    public static var messageFontSizeRatio: CGFloat = 0.0225

    /// The height of the seperator.
    public static var seperatorHeight: CGFloat = 0.7

    /// The width of the buttons in respect to the device width.
    public static var buttonWidthRatio: CGFloat = 0.9

    /// The height of the button in respect to the height of the device.
    public static var buttonHeightRatio: CGFloat = 0.07

    /// The height of the cancel button in respect to the height of the device.
    public static var cancelButtonHeightRatio: CGFloat = 0.07

    /// The width ratio of the dialog view in respect to the width of the device.
    public static var widthRatio: CGFloat = 0.9
    
    public static var imageWidthRatio: CGFloat = 0.4
}

@objc
public class AZDialogViewController: UIViewController{

    //MARK: - Private Properties
    
    /// The image view.
    fileprivate var imageView: UIImageView!
    
    /// The Title Label.
    fileprivate var titleLabel: UILabel!
    
    /// The message label.
    fileprivate var messageLabel: UILabel!
    
    /// The cancel button.
    fileprivate var cancelButton: AZCancelButton!
    
    /// The stackview that holds the buttons.
    fileprivate var buttonsStackView: UIStackView!
    
    /// The stack that holds all the view
    fileprivate var generalStackView: UIStackView!
    
    /// The seperatorView
    fileprivate var separatorView: UIView!
    
    /// The button on the left
    fileprivate var leftToolItem: UIButton!
    
    /// The button on the right
    fileprivate var rightToolItem: UIButton!
    
    /// The array which holds the actions
    fileprivate var actions: [AZDialogAction?]!
    
    /// The primary draggable view.
    fileprivate var baseView: BaseView!
        
    /// Did finish animating
    fileprivate var didInitAnimation = false
    
    /// The general stack view top constraint
    fileprivate var generalStackViewTopConstraint: NSLayoutConstraint!
    
    /// The cancel button constraint
    fileprivate var cancelButtonHeightConstraint: NSLayoutConstraint!{
        willSet{
            if cancelButtonHeightConstraint != nil { cancelButtonHeightConstraint.isActive = false }
        }didSet{
            cancelButtonHeightConstraint.isActive = true
        }
    }
    
    //The height constraint of the custom view `container`
    fileprivate var customViewHeightAnchor: NSLayoutConstraint!{
        willSet{
            if customViewHeightAnchor != nil { customViewHeightAnchor.isActive = false }
        }didSet{
            customViewHeightAnchor.isActive = true
        }
    }
    
    fileprivate var baseViewCenterYConstraint: NSLayoutConstraint!{
        willSet{
            if baseViewCenterYConstraint != nil {baseViewCenterYConstraint.isActive = false }
        }didSet{
            baseViewCenterYConstraint.isActive = true
        }
    }
    
    // Title of the dialog.
    fileprivate var mTitle: String?{
        didSet{
            if titleLabel != nil,generalStackView != nil {
                titleLabel.text = mTitle
                if mTitle == nil || mTitle?.count == 0{
                    titleLabel.isHidden = true
                    separatorView.isHidden = true
                }else{
                    titleLabel.isHidden = false
                    separatorView.isHidden = false
                }
                animateStackView(completionBlock: {}, withOptionalAnimations: {})
            }
        }
    }
    
    // Message of the dialog.
    fileprivate var mMessage: String?{
        didSet{
            if messageLabel != nil,generalStackView != nil {
                messageLabel.text = mMessage
                if mMessage == nil || mMessage?.count == 0{
                    messageLabel.isHidden = true
                }else{
                    messageLabel.isHidden = false
                }
                animateStackView(completionBlock: {}, withOptionalAnimations: {})
            }
        }
    }
    
    
    // Helper to get the real device width
    fileprivate var deviceWidth: CGFloat {
        let view = UIScreen.main
        let realValue = (view.bounds.width < view.bounds.height ? view.bounds.width : view.bounds.height)
        //let value = (realValue > 414 ? realValue / 2 : realValue)
        let value = UIDevice.current.userInterfaceIdiom == .pad ? realValue / 2 : realValue
        return value
    }
    
    // Helper to get the real device height
    fileprivate var deviceHeight: CGFloat {
        let view = UIScreen.main
        let safeAreaRemoval = parentSafeArea.sum
        let realValue = (view.bounds.width < view.bounds.height ? view.bounds.height : view.bounds.width) - safeAreaRemoval

        //let value = ((realValue > 736 && realValue < 818) ? realValue / 2 : realValue)
        let value = UIDevice.current.userInterfaceIdiom == .pad ? realValue / 2 : realValue
        return value
    }

    //used only if device is iPhone X
    fileprivate var parentSafeArea: UIEdgeInsets = .zero

    fileprivate var onAppearCompletion: ((AZDialogViewController) -> Void)?
    
    //MARK: - Getters

    @objc
    public fileprivate(set) var spacing: CGFloat = -1.0

    @objc
    public fileprivate(set) var stackSpacing: CGFloat = 0.0

    @objc
    public fileprivate(set) var sideSpacing: CGFloat = 20.0

    @objc
    public fileprivate(set) var buttonHeight: CGFloat = 0.0

    @objc
    public fileprivate(set) var cancelButtonHeight:CGFloat = 0.0

    @objc
    public fileprivate(set) var titleFontSize: CGFloat = 0.0

    @objc
    public fileprivate(set) var messageFontSize: CGFloat = 0.0

    @objc
    public fileprivate(set) var font: UIFont = .systemFont(ofSize: 16)

    @objc
    public fileprivate(set) var fontBold: UIFont = .systemFont(ofSize: 24, weight: .semibold)

    @objc
    public fileprivate(set) var widthRatio: CGFloat = DialogDefaults.widthRatio

    @objc
    public fileprivate(set) lazy var container: UIView = UIView()

    @objc
    public fileprivate(set) lazy var blurView: UIVisualEffectView = {
        let view = UIVisualEffectView()
        view.alpha = 0
        return view
    }()
    
    @objc
    public fileprivate(set) lazy var baseBackgroundImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.backgroundColor = .clear
        imageView.contentMode = .scaleAspectFit
        imageView.alpha = 0
        return imageView
    }()
    
    @objc
    public fileprivate(set) lazy var gestureRecognizer = UIPanGestureRecognizer(
        target: self,
        action: #selector(AZDialogViewController.handlePanGesture(_:))
    )

    @objc
    public var dialogView: UIView? {
        return baseView
    }
    
    //MARK: - Public

    @objc
    public var blurBackground: Bool = true

    @objc
    public var blurEffectStyle: UIBlurEffect.Style = .dark
        
    public var baseBackgroundImage: UIImage? = nil

    /// Show separator
    @objc
    public var showSeparator = true
    
    /// Separator Color
    @objc
    public var separatorColor: UIColor = .white {
        didSet{
            separatorView?.backgroundColor = separatorColor
        }
    }
    
    /// Allow dismiss when touching outside of the dialog (touching the background)
    @objc
    public var dismissWithOutsideTouch = true
    
    /// Allow users to drag the dialog
    @objc
    public var allowDragGesture = true
    
    /// Button style closure, called when setting up an action. Where the 1st parameter is a reference to the button, the 2nd is the height of the button and the 3rd is the position of the button (index).
    @objc
    public var buttonStyle: ((UIButton,_ height: CGFloat,_ position: Int)->Void)?

    @objc
    public var buttonInit: ((_ index: Int) -> UIButton?)?
    
    /// Left Tool Style, is the style (closure) that is called when setting up the left tool item. Make sure to return true to show the item.
    @objc
    public var leftToolStyle: ((UIButton)->Bool)?{
        didSet{
            setupToolItems()
        }
    }
    
    /// Right Tool Style, is the style (closure) that is called when setting up the right tool item. Make sure to return true to show the item.
    @objc
    public var rightToolStyle: ((UIButton)->Bool)? {
        didSet{
            setupToolItems()
        }
    }
    
    /// The action that is triggered when tool is clicked.
    @objc
    public var leftToolAction: ((UIButton)->Void)?
    
    /// The action that is triggered when tool is clicked.
    @objc
    public var rightToolAction: ((UIButton)->Void)?
    
    /// The cancel button style. where @UIButton is the refrence to the button, @CGFloat is the height of the button and @Bool is the value you return where true would show the button and false won't.
    @objc
    public var cancelButtonStyle: ((AZCancelButton,CGFloat)->Bool)?
    
    /// Image handler, used when setting up an image using some sort of process.
    @objc
    public var imageHandler: ((UIImageView)->Bool)?
    
    /// Dismiss direction [top,bottom,both,none]
    @objc
    public var dismissDirection: AZDialogDismissDirection = .both
    
    /// Background alpha. default is 0.2
    @objc
    public var backgroundAlpha: CGFloat = 0.2
    
    /// Animation duration.
    @objc
    public var animationDuration: TimeInterval = 0.2
    
    /// The offset of the dialog.
    @objc
    public var contentOffset: CGFloat = 0.0 {
        didSet{
            if let baseView = self.baseView{
                baseViewCenterYConstraint =
                    baseView.centerYAnchor.constraint(equalTo: view.centerYAnchor,constant: contentOffset)
                
                let center = self.view.center
                let offset = contentOffset
                UIView.animate(withDuration: animationDuration){
                    baseView.center = CGPoint(x: center.x ,y: center.y + offset)
                }
                baseView.lastLocation = baseView.center
            }
        }
    }
    
    /// Change the color of titleLabel
    @objc
    public var titleColor: UIColor? {
        didSet {
            titleLabel?.textColor = titleColor
        }
    }
    
    /// Change the color of messageLabel
    @objc
    public var messageColor: UIColor? {
        didSet {
            messageLabel?.textColor = messageColor
        }
    }
    
    /// Change the color of alert container
    @objc
    public var alertBackgroundColor: UIColor? {
        didSet {
            baseView?.backgroundColor = alertBackgroundColor
        }
    }
    
    /// Change the title of the dialog
    @objc
    public override var title: String?{
        get{
            return mTitle
        }set{
            mTitle = newValue
        }
    }
    
    /// Change the message of the dialog
    @objc
    public var message: String? {
        get{
            return mMessage
        }set{
            mMessage = newValue
        }
    }
    
    /// Change the height of the custom view
    @objc
    public var customViewSizeRatio: CGFloat = 0.0{
        didSet{
            customViewHeightAnchor =
                container.heightAnchor
                    .constraint(equalTo: container.widthAnchor, multiplier: customViewSizeRatio)
            
            let alpha: CGFloat = customViewSizeRatio > 0.0 ? 1.0 : 0.0
            animateStackView(completionBlock: { [weak self] in
                self?.container.alpha = alpha
            }, withOptionalAnimations: {})
        }
    }
    
    /// Change the text of the cancel button
    @objc
    public var cancelTitle: String = "CANCEL"{
        didSet{
            cancelButton?.setTitle(cancelTitle, for: [])
        }
    }
    
    /// Use this to hide/show the cancel button
    @objc
    public var cancelEnabled: Bool = false{
        willSet{
            //design the button if possible
            if newValue, cancelButton != nil, cancelButtonHeight != 0  {
                _ = cancelButtonStyle?(cancelButton,cancelButtonHeight)
            }
            
        }
        didSet{
            //safe check if cancel button is not nil
            if cancelButton != nil {
                
                //update the height constraint
                cancelButtonHeightConstraint =
                    cancelButton.heightAnchor
                        .constraint(equalToConstant: cancelButtonHeight * (cancelEnabled ? 1.0 : 0.0))
                
                //animate with alpha
                let alpha: CGFloat = (cancelEnabled ? 1.0 : 0.0)
                
                //copy values for use in closure
                let newValue = cancelEnabled
                if newValue {cancelButton.isHidden = false}
                
                //animate stack view with completion block and additional animations
                animateStackView(completionBlock: { [weak self] in
                    if !newValue {
                        self?.cancelButton.isHidden = true
                    }
                    
                }) {[weak self] in
                    self?.cancelButton?.alpha = alpha
                    
                }
            }
            
            
        }
    }
    
    /// Enables the rubber effect you would see on a scroll view.
    @objc
    public var rubberEnabled: Bool = true
    
    /// Returns the estimated dialog frame height.
    @objc
    public var estimatedHeight: CGFloat {
        
        if isViewLoaded{
            return baseView.bounds.height
        }
        
        func heightForView(_ text:String, font:UIFont, width:CGFloat) -> CGFloat{
            let label:UILabel = UILabel(frame: CGRect(x: 0, y: 0, width: width, height: CGFloat.greatestFiniteMagnitude))
            label.numberOfLines = 0
            label.lineBreakMode = NSLineBreakMode.byWordWrapping
            label.font = font
            label.text = text
            label.textAlignment = .center
            
            label.sizeToFit()
            return label.frame.height
        }
        
        var titleFontSize: CGFloat
        var messageFontSize: CGFloat
        var buttonHeight: CGFloat
        var cancelButtonHeight: CGFloat
        
        let width: CGFloat = UIScreen.main.bounds.width
        let height: CGFloat = UIScreen.main.bounds.height
        let fontBold = self.fontBold
        let font = self.font
        let showSeparator = self.showSeparator
        let mTitle = self.mTitle
        let mMessage = self.mMessage
        let spacing = height * DialogDefaults.spacingRatio
        let sideSpacing: CGFloat = 20.0
        let showImage = imageView.image != nil
        let side: CGFloat = width / 8
        let labelWidth: CGFloat = width - side * 2 - sideSpacing
        let imageHolderSize: CGFloat = showImage ? baseView.frame.width * DialogDefaults.imageWidthRatio : 0
        let imageMultiplier:CGFloat = showImage ? 0.0 : 1.0
        
        titleFontSize = height * DialogDefaults.titleFontSizeRatio
        let titleFont = fontBold.withSize(titleFontSize)
        let titleHeight:CGFloat = mTitle == nil ? 0.0 : heightForView(mTitle!, font: titleFont, width: labelWidth)
        
        let seperatorHeight: CGFloat = showSeparator ? DialogDefaults.seperatorHeight : 0.0
        let seperatorMultiplier: CGFloat = seperatorHeight > 0.0 ? 1.0 : 0.0
        
        messageFontSize = height * DialogDefaults.messageFontSizeRatio
        let labelFont = font.withSize(messageFontSize)
        let messageLableHeight:CGFloat = mMessage == nil ? 0 : heightForView(mMessage!, font: labelFont, width: labelWidth)
        let messageLabelMultiplier: CGFloat = messageLableHeight > 0 ? 1.0 : 0.0
        
        buttonHeight = CGFloat(Int(height * DialogDefaults.buttonHeightRatio))
        let stackViewSize: CGFloat = CGFloat(self.actions.count) * buttonHeight + CGFloat(self.actions.count-1) * (stackSpacing)
        let stackMultiplier:CGFloat = stackViewSize > 0 ? 1.0 : 0.0
        
        cancelButtonHeight = height * DialogDefaults.cancelButtonHeightRatio
        let cancelMultiplier: CGFloat = cancelEnabled ? 1.0 : 0.0
        
        let spacingCalc = 3 * spacing + spacing * (imageMultiplier + seperatorMultiplier + messageLabelMultiplier + 2 * stackMultiplier)
        
        var baseViewHeight:CGFloat = 0.0
        
        baseViewHeight += spacingCalc
        baseViewHeight += imageHolderSize
        baseViewHeight += titleHeight
        baseViewHeight += seperatorHeight
        baseViewHeight += messageLableHeight
        baseViewHeight += stackViewSize
        baseViewHeight += cancelButtonHeight * cancelMultiplier
        
        return baseViewHeight
    }
    
    /// Add an action button to the dialog. Make sure you add the actions before calling the .show() function.
    ///
    /// - Parameter action: The AZDialogAction.
    @objc
    public func addAction(_ action: AZDialogAction){
        actions.append(action)
        
        if buttonsStackView != nil{
            let button = setupButton(index: actions.count-1)
            self.buttonsStackView.addArrangedSubview(button)
            //button.frame = buttonsStackView.bounds
            button.center = CGPoint(x: buttonsStackView.bounds.midX,y: buttonsStackView.bounds.maxY)
            animateStackView(completionBlock: {}, withOptionalAnimations: {})
        }
    }
    
    /// Remove a button at a certain index.
    ///
    /// - Parameter index: The index at which you would like to remove the action.
    @objc
    public func removeAction(at index: Int){
        if actions.count <= index{
            return
        }
        
        actions.remove(at: index)
        
        if buttonsStackView == nil {
            return
        }
        
        for subview in buttonsStackView.arrangedSubviews{
            if subview.tag == index{
                subview.removeFromSuperview()
            }
        }
        
        var i = 0
        for view in buttonsStackView.arrangedSubviews{
            view.tag = i
            i+=1
        }
        
        animateStackView(completionBlock: {}, withOptionalAnimations: {})
    }
    
    /// Remove all actions
    @objc
    public func removeAllActions(){
        actions.removeAll()
        
        for view in buttonsStackView.arrangedSubviews{
            view.removeFromSuperview()
        }
        
        animateStackView(completionBlock: {}, withOptionalAnimations: {})
    }
    
    /// The primary fuction to present the dialog.
    ///
    /// - Parameter controller: The View controller in which you wish to present the dialog.
    @objc
    public func show(in controller: UIViewController, completion: ((AZDialogViewController)->Void)? = nil){
        if #available(iOS 11.0, *) {
            parentSafeArea = controller.view.safeAreaInsets
        }
        onAppearCompletion = completion
        controller.present(self, animated: false,completion: nil)
    }


    /// Use this function to add additional sections to an existing dialog. Note that you can use this function only when the dialog has already appeared.
    ///
    /// - Parameter view: The view you wish to add.
    /// - Returns: Self.
    @objc
    @discardableResult
    public func section(view: UIView) -> Self {

        guard let baseView = baseView else {
            print("Dialog has not been displayed yet. Make sure to display it using \"show()\" before creating a section.")
            return self
        }

        let contentView = SectionView()
        contentView.isUserInteractionEnabled = true
        contentView.addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(handlePanGestureForSection(_:))))

        contentView.layer.cornerRadius = baseView.layer.cornerRadius
        contentView.layer.backgroundColor = alertBackgroundColor?.cgColor ?? UIColor.white.cgColor

        let stackView = UIStackView()
        stackView.distribution = .fill

        contentView.addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor).isActive = true
        stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor).isActive = true
        stackView.topAnchor.constraint(equalTo: contentView.topAnchor).isActive = true
        let bottomStackAnchor = stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        bottomStackAnchor.priority = .init(rawValue: 999)
        bottomStackAnchor.isActive = true

        let lastView: UIView = baseView.subviews.last as? SectionView ?? baseView

        baseView.addSubview(contentView)
        contentView.translatesAutoresizingMaskIntoConstraints = false
        contentView.centerXAnchor.constraint(equalTo: baseView.centerXAnchor).isActive = true
        contentView.topAnchor.constraint(equalTo: lastView.bottomAnchor,constant: spacing).isActive = true
        contentView.widthAnchor.constraint(equalTo: baseView.widthAnchor).isActive = true

        stackView.addArrangedSubview(view)

        return self
    }


    /// Use this function to remove a section at a certain index.
    ///
    /// - Parameter index: The index of the section.
    public func removeSection(_ index: Int) {
        guard let baseView = baseView else { return }

        let sections = baseView.subviews.filter { $0 is SectionView }

        if sections.count > index {
            sections[index].removeFromSuperview()
        }
    }


    /// This function applies translation to the dialog with animation and then returns it to its original position.
    ///
    /// - Parameters:
    ///   - translation: The translation value.
    ///   - duration: The duration of the overall animation.
    public func applyAnimatedTranslation(_ translation: CGFloat, duration: TimeInterval = 0.35){

        let yTranslation = baseView.lastLocation.y + translation

        UIView.animate(withDuration: duration / 2.0, animations: { [weak self] in
            guard let `self` = self else { return }
            self.baseView.center = CGPoint(x: self.baseView.lastLocation.x , y: yTranslation)
        }) { (completion) in
            var point = self.view.center
            point.y = point.y + self.contentOffset
            UIView.animate(withDuration: duration / 2.0) {
                [weak self] () -> Void in self?.baseView.center = point
            }
        }
    }
    
    //MARK: - Overriding methods
    
    /// The primary function to dismiss the dialog.
    ///
    /// - Parameters:
    ///   - animated: Should it dismiss with animation? default is true.
    ///   - completion: Completion block that is called after the controller is dismiss.
    override public func dismiss(animated: Bool = true,completion: (()->Void)?=nil){
        if animated {
            UIView.animate(withDuration: animationDuration, animations: { [weak self] () -> Void in
                if let `self` = self,let baseView = self.baseView,let view = self.view{
                    baseView.center.y = view.bounds.maxY + baseView.bounds.midY
                    if !self.blurBackground {
                        view.backgroundColor = .clear
                    }else {
                        self.blurView.fadeOutEffect(withDuration: self.animationDuration)
                    }

                }
                }, completion: { (complete) -> Void in
                    super.dismiss(animated: false, completion: completion)
            })
        }else{
            super.dismiss(animated: false, completion: completion)
        }
    }

    
    /// Creates the view that the controller manages.
    override public func loadView() {
        super.loadView()
        
        baseView = BaseView()
        generalStackView = UIStackView()
        imageView = UIImageView()
        buttonsStackView = UIStackView()
        titleLabel = UILabel()
        messageLabel = UILabel()
        cancelButton = AZCancelButton(type: .system)
        separatorView = UIView()
        leftToolItem = UIButton(type: .system)
        rightToolItem = UIButton(type: .system)
        
        if spacing == -1 {spacing = deviceHeight * DialogDefaults.spacingRatio}
        let showImage = imageHandler?(imageView) ?? false
        
        // Disable translate auto resizing mask into constraints
        baseView.translatesAutoresizingMaskIntoConstraints = false
        generalStackView.translatesAutoresizingMaskIntoConstraints = false
        imageView.translatesAutoresizingMaskIntoConstraints = false
        cancelButton.translatesAutoresizingMaskIntoConstraints = false
        leftToolItem.translatesAutoresizingMaskIntoConstraints = false
        rightToolItem.translatesAutoresizingMaskIntoConstraints = false
        baseBackgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(baseView)
        view.insertSubview(blurView, belowSubview: baseView)
        
        baseView.addSubview(baseBackgroundImageView)
        baseView.addSubview(generalStackView)
        baseView.addSubview(cancelButton)
        
        if showImage {
            generalStackView.addArrangedSubview(imageView)
        }
       
        generalStackView.addArrangedSubview(titleLabel)
        generalStackView.addArrangedSubview(separatorView)
        generalStackView.addArrangedSubview(messageLabel)
        generalStackView.addArrangedSubview(container)
        generalStackView.addArrangedSubview(buttonsStackView)
                
        
        //setup image
        setupImage(showImage: showImage)
        
        //Setup general stack view
        setupGeneralStackView()
        
        // Setup Title Label
        setupTitleLabel()
        
        // Setup Seperator Line
        setupSeparator()
        
        // Setup Message Label
        setupMessageLabel()

        //Setup Custom View
        setupContainer()
        
        // Setup Buttons (StackView)
        setupButtonsStack()
        
        // Setup Cancel button
        setupCancelButton()
        
        // Setup Base View
        setupBaseView()
        
        // Setup Base Background Image View
        setupBaseBackgroundImageView()
        
        // Setup Blur View
        setupBlurView()

        // Setup Tool Items
        setupToolItems()
        
    }
    
    /// Called after the controller's view is loaded into memory.
    override public func viewDidLoad() {
        super.viewDidLoad()
        
        createGesutre(for: view)
        createGesutre(for: baseView)
        createGesutre(for: container)
        
        baseView.addGestureRecognizer(gestureRecognizer)
        
        baseView.layer.cornerRadius = 8
        baseView.layer.backgroundColor = alertBackgroundColor?.cgColor ?? UIColor.white.cgColor
        baseView.layer.shadowColor = UIColor(resource: .backgroundLightGray).withAlphaComponent(0.5).cgColor
        baseView.layer.shadowOpacity = 1
        baseView.layer.shadowOffset = .zero
        baseView.layer.shadowRadius = 3
        baseView.layer.shouldRasterize = true
        baseView.layer.rasterizationScale = UIScreen.main.scale
        
        baseView.isHidden = true
        baseView.lastLocation = self.view.center
        baseView.lastLocation.y = baseView.lastLocation.y + contentOffset
    }
    
    /// Notifies the view controller that its view was added to a view hierarchy.
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if !didInitAnimation{
            didInitAnimation = true
            baseView.center.y = self.view.bounds.maxY + baseView.bounds.midY
            baseView.isHidden = false

            baseBackgroundImageViewUpdateHeightConstraint(height: baseView.frame.height)
            
            if blurBackground {
                blurView.alpha = 1
            }
            
            UIView.animate(withDuration: animationDuration,
                           delay: 0,
                           usingSpringWithDamping: 1,
                           initialSpringVelocity: 6.0,
                           options: []) { [weak self] in
                if let `self` = self {
                    self.baseView.center = self.view.center
                    self.baseView.center.y = self.baseView.center.y + self.contentOffset
                    if self.blurBackground {
                        self.blurView.fadeInEffect(self.blurEffectStyle, withDuration: self.animationDuration)
                    } else {
                        let backgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: self.backgroundAlpha)
                        self.view.backgroundColor = backgroundColor
                    }
                }
                // call apperance completion
                guard let `self` = self, let onAppearCompletion = self.onAppearCompletion else { return }
                onAppearCompletion(self)
                self.onAppearCompletion = nil
            } completion: { _ in }
        }
    }
    
    /// Returns a newly initialized view controller with the nib file in the specified bundle.
    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        setup()
    }
    
    /// Not been implemented
    required public init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    /// Primary initializer
    ///
    /// - Parameters:
    ///   - title: The title that will be set on the dialog.
    ///   - message: The message that will be set on the dialog.
    ///   - spacing: The vertical spacing between views.
    ///   - stackSpacing: The vertical spacing between the buttons.
    ///   - sideSpacing: The spacing on the side of the views (Between the views and the base dialog view)
    ///   - titleFontSize: The title font size.
    ///   - messageFontSize: The message font size.
    ///   - buttonsHeight: The buttons' height.
    ///   - cancelButtonHeight: The cancel button height.
    ///   - fontName: The font name that will be used for the message label and the buttons.
    ///   - boldFontName: The font name that will be used for the title.
    public convenience init(
        title: String? = nil,
        message: String? = nil,
        verticalSpacing spacing: CGFloat = -1,
        buttonSpacing stackSpacing:CGFloat = 10,
        sideSpacing: CGFloat = 20,
        titleFontSize: CGFloat = 0,
        messageFontSize: CGFloat = 0,
        buttonsHeight: CGFloat = 0,
        cancelButtonHeight: CGFloat = 0,
        font: UIFont = .systemFont(ofSize: 16),
        boldFont: UIFont = .systemFont(ofSize: 24, weight: .semibold),
        widthRatio: CGFloat = DialogDefaults.widthRatio
    ){
        self.init(nibName: nil, bundle: nil)
        
        mTitle = title
        mMessage = message
        self.spacing = spacing
        self.stackSpacing = stackSpacing
        self.sideSpacing = sideSpacing
        self.titleFontSize = titleFontSize
        self.messageFontSize = messageFontSize
        self.buttonHeight = buttonsHeight
        self.cancelButtonHeight = cancelButtonHeight
        self.font = font
        self.fontBold = boldFont
        self.widthRatio = widthRatio
    }
    
    /// Selector method - used to handle the dragging.
    ///
    /// - Parameter sender: The Gesture Recognizer.
    @objc internal func handlePanGesture(_ sender: UIPanGestureRecognizer){

        //if panning is disabled return
        if !allowDragGesture{
            return
        }
        
        //copy current offset
        let contentOffset = self.contentOffset
        
        //copy animation duration
        let animationDuration = self.animationDuration
        
        //get pan translation
        let translation = sender.translation(in: self.view)
        
        let yTranslation: CGFloat
        
        let centerWithOffset = view.center.y + contentOffset
        
        //check if should rubber:
            //view will rubber only if:
            //- rubber is enabled
            //- the view is above the center
            //- dismiss direction is bottom only.
        if rubberEnabled &&
            dismissDirection == .bottom &&
            baseView.center.y + translation.y < centerWithOffset {

            let distanceFromCenter = abs(centerWithOffset - (baseView.lastLocation.y + translation.y))
            let precentage = sqrt(1.0 / (distanceFromCenter + 1.0)) + 0.10
            yTranslation = baseView.lastLocation.y + translation.y * precentage
        }else{
            yTranslation = baseView.lastLocation.y + translation.y
        }
        
        //apply new center
        baseView.center = CGPoint(x: baseView.lastLocation.x , y: yTranslation)
        
        //create `return to center` function.
        let returnToCenter:(CGPoint,Bool)->Void = { [weak self] (finalPoint,animate) in
            var point = finalPoint
            point.y = point.y + contentOffset
            if !animate {
                self?.baseView.center = point
                return
            }
            UIView.animate(withDuration: 0.35,
                           delay: 0,
                           usingSpringWithDamping: 0.5,
                           initialSpringVelocity: 2.0,
                           options: [],
                           animations: { [weak self] () -> Void in self?.baseView.center = point },
                           completion: nil)
        }
        
        //create `dismiss in direction` function.
        let dismissInDirection:(CGPoint)->Void = { [weak self] (finalPoint) in
            if let `self` = self {
                UIView.animate(withDuration: animationDuration, animations: { () -> Void in
                    self.baseView.center = finalPoint
                    self.view.backgroundColor = .clear

                    if self.blurBackground {
                        self.blurView.fadeOutEffect(withDuration: self.animationDuration)
                    }

                }, completion: { (complete) -> Void in
                    self.dismiss(animated: false, completion: nil)
                })
            }
        }
        
        //calculate final point, default is center.
        var finalPoint = view.center
        
        //on gesture ended (by user)
        if sender.state == .ended{
            
            //calculate velocity
            let velocity = sender.velocity(in: view)
            
            //calculate magnitude
            let mag = sqrtf(Float(velocity.x * velocity.x) + Float(velocity.y * velocity.y))
            
            //calculate slide multitude
            let slideMult = mag / 200
            
            //check if to dismiss.
            let dismissWithGesture = dismissDirection != .none ? true : false
            
            if dismissWithGesture && slideMult > 1 {
                //dismiss
                if velocity.y > 0{
                    //dismiss downward
                    if dismissDirection == .bottom || dismissDirection == .both {
                        finalPoint.y = view.frame.maxY + baseView.bounds.midY + (imageView?.frame.height ?? 0.0)
                        dismissInDirection(finalPoint)
                    }else{
                        returnToCenter(finalPoint,true)
                    }
                }else{
                    
                    //dismiss upward
                    if dismissDirection == .top || dismissDirection == .both {
                        finalPoint.y = -baseView.bounds.midY
                        dismissInDirection(finalPoint)
                    }else{
                        returnToCenter(finalPoint,true)
                    }
                }
            }else{
                //return to center
                returnToCenter(finalPoint,true)
            }
        }
        
        if sender.state == .cancelled || sender.state == .failed{
            returnToCenter(finalPoint,false)
        }
        
        
    }

    @objc internal func handlePanGestureForSection(_ sender: UIPanGestureRecognizer){
        handlePanGesture(sender)
    }

    /// Selector method - used to handle view touch.
    ///
    /// - Parameter sender: The Gesture Recognizer.
    @objc internal func handleTapGesture(_ sender: UITapGestureRecognizer){
        if sender.view is BaseView || sender.view == container{
            return
        }
        if dismissWithOutsideTouch{
            self.dismiss()
        }
    }
    
    /// Selector method - used when cancel button is clicked.
    ///
    /// - Parameter sender: The cancel button.
    @objc internal func cancelAction(_ sender: AZCancelButton){
        sender.handler?(self)
    }
    
    /// Selector method - used when left tool item button is clicked.
    ///
    /// - Parameter sender: The left tool button.
    @objc internal func handleLeftTool(_ sender: UIButton){
        leftToolAction?(sender)
    }
    
    /// Selector method - used when right tool item button is clicked.
    ///
    /// - Parameter sender: The right tool button.
    @objc internal func handleRightTool(_ sender: UIButton){
        rightToolAction?(sender)
    }

    /// Selector method - used when one of the action buttons are clicked.
    ///
    /// - Parameter sender: Action Button
    @objc
    internal func handleAction(_ sender: UIButton){
        (actions[sender.tag]!.handler)?(self)
    }
    
    /// Setup Image View
    fileprivate func setupImage(showImage: Bool) {
        imageView.backgroundColor = .clear
        if showImage {
            imageView.isHidden = false
            imageView.heightAnchor.constraint(equalTo: baseView.widthAnchor, multiplier: DialogDefaults.imageWidthRatio).isActive = true
            imageView.widthAnchor.constraint(equalTo: baseView.widthAnchor, multiplier: DialogDefaults.imageWidthRatio).isActive = true
        } else {
            imageView.isHidden = true
        }
    }
    
    /// Setup general stack view
    fileprivate func setupGeneralStackView(){
        generalStackView.distribution = .fill
        generalStackView.alignment = .center
        generalStackView.axis = .vertical
        generalStackView.spacing = stackSpacing
        
        generalStackView.centerXAnchor.constraint(equalTo: baseView.centerXAnchor).isActive = true
        generalStackView.leftAnchor.constraint(equalTo: baseView.leftAnchor,constant: sideSpacing/2).isActive = true
        generalStackView.rightAnchor.constraint(equalTo: baseView.rightAnchor,constant: -sideSpacing/2).isActive = true
        
        generalStackViewTopConstraint =
            generalStackView.topAnchor.constraint(equalTo: baseView.topAnchor, constant: 32)
        generalStackViewTopConstraint.isActive = true
    }
    
    /// Setup Title Label
    fileprivate func setupTitleLabel(){
        
        if titleFontSize == 0 { titleFontSize = deviceHeight * DialogDefaults.titleFontSizeRatio }
        let titleFont = fontBold.withSize(titleFontSize)
        //let titleHeight:CGFloat = mTitle == nil ? 0 : heightForView(mTitle!, font: titleFont!, width: deviceWidth * 0.6)
        titleLabel.numberOfLines = 0
        titleLabel.lineBreakMode = NSLineBreakMode.byWordWrapping
        titleLabel.text = mTitle
        titleLabel.font = titleFont
        titleLabel.textAlignment = .center
        titleLabel.widthAnchor.constraint(lessThanOrEqualTo: messageLabel.widthAnchor, multiplier: 1.0).isActive = true
        if let titleColor = titleColor {
            titleLabel.textColor = titleColor
        }
    }
    
    /// Setup Seperator Line
    fileprivate func setupSeparator(){
        let seperatorHeight: CGFloat = self.showSeparator ? DialogDefaults.seperatorHeight : 0.0
        separatorView.backgroundColor = separatorColor
        separatorView.widthAnchor.constraint(equalTo: titleLabel.widthAnchor, multiplier: 1.0).isActive = true
        separatorView.heightAnchor.constraint(equalToConstant: seperatorHeight).isActive = true
    }
    
    /// Setup Message Label
    fileprivate func setupMessageLabel(){
        if messageFontSize == 0 {messageFontSize = deviceHeight * DialogDefaults.messageFontSizeRatio}
        let labelFont = font.withSize(messageFontSize)
        messageLabel.numberOfLines = 0
        messageLabel.lineBreakMode = NSLineBreakMode.byWordWrapping
        messageLabel.font = labelFont
        messageLabel.text = mMessage
        messageLabel.textAlignment = .center
        if let messageColor = messageColor {
            messageLabel.textColor = messageColor
        }
    }
    
    /// Setup Custom View
    fileprivate func setupContainer(){
        container.alpha = customViewSizeRatio > 0 ? 1.0 : 0.0
        container.widthAnchor.constraint(equalTo: generalStackView.widthAnchor, multiplier: 1.0).isActive = true
        customViewHeightAnchor = container.heightAnchor.constraint(equalTo: container.widthAnchor, multiplier: customViewSizeRatio)
    }
    
    /// Setup Buttons (StackView)
    fileprivate func setupButtonsStack(){
        buttonsStackView.distribution = .fill
        buttonsStackView.alignment = .fill
        buttonsStackView.axis = .vertical
        buttonsStackView.spacing = stackSpacing
        buttonsStackView.widthAnchor.constraint(equalTo: baseView.widthAnchor, multiplier: DialogDefaults.buttonWidthRatio).isActive = true
        
        for i in 0 ..< actions.count{
            let button = setupButton(index: i)
            buttonsStackView.addArrangedSubview(button)
        }
    }
    
    /// A helper function to setup the button.
    ///
    /// - Parameters:
    ///   - index: The index for the current button.
    ///
    fileprivate func setupButton(index i:Int) -> UIButton{
        if buttonHeight == 0 {buttonHeight = CGFloat(Int(deviceHeight * DialogDefaults.buttonHeightRatio))}

        let finButton: UIButton

        if let button: UIButton = self.buttonInit?(i) {
            finButton = button
        }else {
            let button = UIButton(type: .custom)
            button.setTitleColor(button.tintColor, for: [])
            button.layer.borderColor = button.tintColor.cgColor
            button.layer.borderWidth = 1
            button.layer.cornerRadius = buttonHeight/2
            finButton = button
        }

        let action = actions[i]
        finButton.setTitle(action?.title, for: [])
        finButton.isExclusiveTouch = true

        finButton.titleLabel?.font = font.withSize(buttonHeight * 0.4)
        finButton.titleLabel?.adjustsFontSizeToFitWidth = true
        finButton.translatesAutoresizingMaskIntoConstraints = false
        let heightAnchor = finButton.heightAnchor.constraint(equalToConstant: buttonHeight)
        
        if actions.count == 1, i == 0 {
            heightAnchor.priority = UILayoutPriority(rawValue: 999)
        }
        
        heightAnchor.isActive = true
        self.buttonStyle?(finButton,buttonHeight,i)
        finButton.tag = i
        finButton.addTarget(self, action: #selector(AZDialogViewController.handleAction(_:)), for: .touchUpInside)
        return finButton
    }
    
    /// Setup Cancel Button
    fileprivate func setupCancelButton(){
        if cancelButtonHeight == 0 {cancelButtonHeight = deviceHeight * DialogDefaults.cancelButtonHeightRatio}
        cancelButton.setTitle(cancelTitle, for: [])
        cancelButton.titleLabel?.font = font.withSize(cancelButtonHeight * 0.433)
        let showCancelButton = (cancelButtonStyle?(cancelButton,cancelButtonHeight) ?? false) && cancelEnabled
        let cancelMultiplier: CGFloat = showCancelButton ? 1.0 : 0.0
        cancelButton.isHidden = (showCancelButton ? cancelButtonHeight : 0) <= 0
        cancelButton.topAnchor.constraint(equalTo: generalStackView.bottomAnchor,constant: spacing).isActive = true
        cancelButton.centerXAnchor.constraint(equalTo: baseView.centerXAnchor).isActive = true
        cancelButton.widthAnchor.constraint(equalTo: buttonsStackView.widthAnchor).isActive = true
        cancelButton.bottomAnchor.constraint(equalTo: baseView.bottomAnchor,constant: -spacing).isActive = true
        
        cancelButtonHeightConstraint = cancelButton.heightAnchor.constraint(equalToConstant: cancelButtonHeight  * cancelMultiplier)
        cancelButton.addTarget(self, action: #selector(AZDialogViewController.cancelAction(_:)), for: .touchUpInside)
    }
    
    /// Setup BaseView
    fileprivate func setupBaseView(){
        self.baseView.isExclusiveTouch = true
        baseView.widthAnchor.constraint(equalToConstant: deviceWidth * widthRatio).isActive = true
        baseView.centerXAnchor.constraint(equalTo: view.centerXAnchor,constant: 0).isActive = true
        baseViewCenterYConstraint =
            baseView.centerYAnchor.constraint(equalTo: view.centerYAnchor,constant: contentOffset)
    }
    
    /// Setup BaseBackgroundImageView
    fileprivate func setupBaseBackgroundImageView() {
        baseBackgroundImageView.topAnchor.constraint(equalTo: baseView.topAnchor).isActive = true
        baseBackgroundImageView.widthAnchor.constraint(equalToConstant: deviceWidth * widthRatio).isActive = true
        
        if let baseBackgroundImage = baseBackgroundImage {
            baseBackgroundImageView.image = baseBackgroundImage
            baseBackgroundImageView.alpha = 1
        }
    }
    
    ///Setup Blur View
    fileprivate func setupBlurView() {
        self.blurView.translatesAutoresizingMaskIntoConstraints = false
        self.blurView.topAnchor.constraint(equalTo: view.topAnchor).isActive = true
        self.blurView.leadingAnchor.constraint(equalTo: view.leadingAnchor).isActive = true
        self.blurView.trailingAnchor.constraint(equalTo: view.trailingAnchor).isActive = true
        self.blurView.bottomAnchor.constraint(equalTo: view.bottomAnchor).isActive = true
    }
    
    // Setup Tool Items
    fileprivate func setupToolItems(){



        if let leftToolItem = leftToolItem, leftToolStyle?(leftToolItem) ?? false{
            leftToolItem.removeFromSuperview()
            baseView.addSubview(leftToolItem)
            leftToolItem.topAnchor.constraint(equalTo: baseView.topAnchor, constant: spacing*2).isActive = true
            leftToolItem.leftAnchor.constraint(equalTo: baseView.leftAnchor,constant: spacing*2).isActive = true
            leftToolItem.widthAnchor.constraint(equalTo: leftToolItem.heightAnchor).isActive = true
            leftToolItem.addTarget(self, action: #selector(AZDialogViewController.handleLeftTool(_:)), for: .touchUpInside)
        }
        
        if let rightToolItem = rightToolItem, rightToolStyle?(rightToolItem) ?? false{
            rightToolItem.removeFromSuperview()
            baseView.addSubview(rightToolItem)
            rightToolItem.topAnchor.constraint(equalTo: baseView.topAnchor, constant: spacing*2).isActive = true
            rightToolItem.rightAnchor.constraint(equalTo: baseView.rightAnchor,constant: -spacing*2).isActive = true
            rightToolItem.widthAnchor.constraint(equalTo: rightToolItem.heightAnchor).isActive = true
            rightToolItem.heightAnchor.constraint(equalToConstant: 20).isActive = true
            rightToolItem.addTarget(self, action: #selector(AZDialogViewController.handleRightTool(_:)), for: .touchUpInside)
        }
    }
    
    // Setup Controller Settings
    fileprivate func setup(){
        actions = [AZDialogAction?]()
        self.modalPresentationStyle = .overCurrentContext
        self.modalTransitionStyle = .crossDissolve
    }
    
    /// Helper function to change the dialog using an animation
    ///
    /// - Parameters:
    ///   - completionBlock: Block that is executed once aniamtions are finished.
    ///   - animations: Additional animations to execute.
    fileprivate func animateStackView(completionBlock: @escaping () -> Void, withOptionalAnimations animations: @escaping () -> Void) {
        UIView.animate(withDuration: animationDuration, animations: { [weak self] in
            animations()
            self?.generalStackView?.setNeedsLayout()
            self?.generalStackView?.layoutIfNeeded()
            self?.baseView?.setNeedsLayout()
            self?.baseView?.layoutIfNeeded()
        }) { completed in
            completionBlock()
        }
    }
    
    fileprivate func baseBackgroundImageViewUpdateHeightConstraint(height: CGFloat) {
        baseBackgroundImageView.heightAnchor.constraint(equalToConstant: height).isActive = true
        baseBackgroundImageView.setNeedsLayout()
    }
    
    fileprivate func createGesutre(for view: UIView){
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(AZDialogViewController.handleTapGesture(_:)))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
}

@objc
public enum AZDialogDismissDirection: Int {
    case top
    case bottom
    case both
    case none
}

@objc
public class AZDialogAction: NSObject{

    @objc
    public var title: String?

    @objc
    public var isEnabled: Bool = true

    @objc
    public var handler: ActionHandler?

    @objc
    public init(title: String,handler: ActionHandler? = nil){
        self.title = title
        self.handler = handler
    }
}

fileprivate class BaseView: UIView{
    
    var lastLocation = CGPoint(x: 0, y: 0)
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        lastLocation = self.center
        super.touchesBegan(touches, with: event)
    }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        for subview in subviews {
            if !subview.isHidden && subview.isUserInteractionEnabled && subview.point(inside: convert(point, to: subview), with: event) {
                return true
            }
        }
        return false
    }
}

fileprivate class SectionView: UIView {}

fileprivate extension UIEdgeInsets{
    var sum: CGFloat {
        return top + right + bottom + left
    }
}

fileprivate extension UIVisualEffectView {

    func fadeInEffect(_ style:UIBlurEffect.Style = .light, withDuration duration: TimeInterval = 1.0) {
        let animator = UIViewPropertyAnimator(duration: duration, curve: .linear) {
            self.effect = UIBlurEffect(style: style)
        }

        animator.startAnimation()
    }

    func fadeOutEffect(withDuration duration: TimeInterval = 1.0, completion: (()->Void)? = nil) {
        let animator = UIViewPropertyAnimator(duration: duration, curve: .linear) {
            self.effect = UIVisualEffect()
        }

        animator.startAnimation()
        animator.addCompletion { (position) in
            completion?()
        }
        //animator.fractionComplete = 1
    }

}

public class AZCancelButton: UIButton {
    @objc
    public var handler: ActionHandler?
}
