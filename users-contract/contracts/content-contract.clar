;; Marketplace & Monetized Web3 Messaging Protocol
;; Focus: Paid messaging, creator economy, message NFTs, premium features

;; Constants
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_INSUFFICIENT_PAYMENT (err u101))
(define-constant ERR_MESSAGE_NOT_FOUND (err u102))
(define-constant ERR_INVALID_PRICE (err u103))
(define-constant ERR_SUBSCRIPTION_EXPIRED (err u104))
(define-constant ERR_ALREADY_PURCHASED (err u105))

;; Fee structure
(define-constant PLATFORM_FEE_PERCENT u5) ;; 5% platform fee
(define-constant MIN_MESSAGE_PRICE u100000) ;; 0.1 STX minimum
(define-constant PREMIUM_SUBSCRIPTION_PRICE u10000000) ;; 10 STX monthly

;; Data Variables
(define-data-var next-message-id uint u1)
(define-data-var next-nft-id uint u1)
(define-data-var platform-treasury principal tx-sender)

;; Creator profiles with monetization settings
(define-map creator-profiles
  { creator: principal }
  {
    display-name: (string-utf8 50),
    bio: (optional (string-utf8 200)),
    message-price: uint,          ;; Price to message this creator
    reply-price: uint,            ;; Price for creator to reply
    premium-tier: bool,           ;; Premium creator status
    subscriber-count: uint,
    total-earned: uint,
    verification-level: uint,     ;; 0=none, 1=basic, 2=verified, 3=celebrity
    custom-emoji: (optional (string-utf8 10))
  })

;; Paid messages with revenue sharing
(define-map paid-messages
  { id: uint }
  {
    sender: principal,
    recipient: principal,
    content-hash: (buff 32),
    price-paid: uint,
    platform-fee: uint,
    creator-earnings: uint,
    timestamp: uint,
    message-type: (string-ascii 15), ;; "paid", "tip", "subscription", "nft"
    exclusive: bool,                 ;; Only accessible to purchaser
    resellable: bool,               ;; Can be resold as NFT
    royalty-percent: uint           ;; Royalty for creator on resales
  })

;; Message NFTs (collectible messages)
(define-map message-nfts
  { nft-id: uint }
  {
    message-id: uint,
    owner: principal,
    creator: principal,
    mint-price: uint,
    current-value: uint,
    transfer-count: uint,
    royalty-earnings: uint,
    metadata-uri: (optional (string-utf8 200))
  })

;; Subscription system
(define-map subscriptions
  { subscriber: principal, creator: principal }
  {
    tier: (string-ascii 10),      ;; "basic", "premium", "vip"
    price-paid: uint,
    expires-at: uint,
    auto-renew: bool,
    benefits: (list 5 (string-ascii 20))
  })

;; Message marketplace (for reselling exclusive messages)
(define-map message-marketplace
  { message-id: uint }
  {
    seller: principal,
    price: uint,
    listed-at: uint,
    exclusive-access: bool,
    view-count: uint,
    highest-bidder: (optional principal),
    highest-bid: uint
  })

;; Premium features unlock
(define-map premium-features
  { user: principal }
  {
    subscription-tier: (string-ascii 10),
    expires-at: uint,
    features: (list 10 (string-ascii 20)), ;; ["priority-send", "custom-emoji", "analytics", etc.]
    messages-sent-today: uint,
    premium-messages-remaining: uint
  })

;; Revenue tracking
(define-map creator-revenue
  { creator: principal, period: uint } ;; period = block-height / 1008 (weekly)
  {
    messages-sold: uint,
    total-revenue: uint,
    platform-fees-paid: uint,
    subscriber-revenue: uint,
    nft-royalties: uint
  })

;; Tipping system
(define-map tips
  { tipper: principal, recipient: principal, tip-id: uint }
  {
    amount: uint,
    message: (optional (string-utf8 100)),
    timestamp: uint,
    public: bool
  })

;; Initialize creator profile
(define-public (create-creator-profile (display-name (string-utf8 50))
                                     (bio (optional (string-utf8 200)))
                                     (message-price uint)
                                     (reply-price uint))
  (let ((creator tx-sender))
    (asserts! (>= message-price MIN_MESSAGE_PRICE) ERR_INVALID_PRICE)
    
    (map-set creator-profiles
      { creator: creator }
      {
        display-name: display-name,
        bio: bio,
        message-price: message-price,
        reply-price: reply-price,
        premium-tier: false,
        subscriber-count: u0,
        total-earned: u0,
        verification-level: u0,
        custom-emoji: none
      })
    
    (ok true)))

;; Send paid message
(define-public (send-paid-message (recipient principal)
                                (content-hash (buff 32))
                                (make-exclusive bool)
                                (make-resellable bool)
                                (tip-amount uint))
  (let ((sender tx-sender)
        (msg-id (get-next-message-id))
        (creator-profile (unwrap! (map-get? creator-profiles { creator: recipient }) ERR_NOT_AUTHORIZED))
        (base-price (get message-price creator-profile))
        (total-price (+ base-price tip-amount))
        (platform-fee (/ (* total-price PLATFORM_FEE_PERCENT) u100))
        (creator-earnings (- total-price platform-fee)))
    
    ;; Transfer payment
    (try! (stx-transfer? total-price sender recipient))
    (try! (stx-transfer? platform-fee recipient (var-get platform-treasury)))
    
    ;; Store paid message
    (map-set paid-messages
      { id: msg-id }
      {
        sender: sender,
        recipient: recipient,
        content-hash: content-hash,
        price-paid: total-price,
        platform-fee: platform-fee,
        creator-earnings: creator-earnings,
        timestamp: stacks-block-height,
        message-type: "paid",
        exclusive: make-exclusive,
        resellable: make-resellable,
        royalty-percent: u10
      })
    
    ;; Update creator earnings
    (map-set creator-profiles
      { creator: recipient }
      (merge creator-profile {
        total-earned: (+ (get total-earned creator-profile) creator-earnings)
      }))
    
    ;; Update revenue tracking
    (let ((period (/ stacks-block-height u1008)))
      (map-set creator-revenue
        { creator: recipient, period: period }
        (merge (default-to {
          messages-sold: u0,
          total-revenue: u0,  
          platform-fees-paid: u0,
          subscriber-revenue: u0,
          nft-royalties: u0
        } (map-get? creator-revenue { creator: recipient, period: period }))
        {
          messages-sold: (+ (default-to u0 (get messages-sold (map-get? creator-revenue { creator: recipient, period: period }))) u1),
          total-revenue: (+ (default-to u0 (get total-revenue (map-get? creator-revenue { creator: recipient, period: period }))) creator-earnings)
        })))
    
    (print {
      event: "paid-message-sent",
      message-id: msg-id,
      sender: sender,
      recipient: recipient,
      amount: total-price,
      exclusive: make-exclusive
    })
    
    (ok msg-id)))

;; Mint message as NFT
(define-public (mint-message-nft (message-id uint) (mint-price uint))
  (let ((nft-id (get-next-nft-id))
        (msg (unwrap! (map-get? paid-messages { id: message-id }) ERR_MESSAGE_NOT_FOUND)))
    
    ;; Only message sender can mint NFT
    (asserts! (is-eq tx-sender (get sender msg)) ERR_NOT_AUTHORIZED)
    (asserts! (get resellable msg) ERR_NOT_AUTHORIZED)
    
    (map-set message-nfts
      { nft-id: nft-id }
      {
        message-id: message-id,
        owner: tx-sender,
        creator: (get recipient msg),
        mint-price: mint-price,
        current-value: mint-price,
        transfer-count: u0,
        royalty-earnings: u0,
        metadata-uri: none
      })
    
    (print {
      event: "message-nft-minted",
      nft-id: nft-id,
      message-id: message-id,
      price: mint-price
    })
    
    (ok nft-id)))

;; Subscribe to creator
(define-public (subscribe-to-creator (creator principal) 
                                   (tier (string-ascii 10))
                                   (duration-blocks uint))
  (let ((subscriber tx-sender)
        (creator-profile (unwrap! (map-get? creator-profiles { creator: creator }) ERR_NOT_AUTHORIZED))
        (subscription-price (if (is-eq tier "premium") u5000000 u2000000)) ;; 5 STX premium, 2 STX basic
        (expires-at (+ stacks-block-height duration-blocks)))
    
    ;; Transfer subscription fee
    (try! (stx-transfer? subscription-price subscriber creator))
    
    (map-set subscriptions
      { subscriber: subscriber, creator: creator }
      {
        tier: tier,
        price-paid: subscription-price,
        expires-at: expires-at,
        auto-renew: false,
        benefits: (if (is-eq tier "premium") 
                    (list "priority-messages" "exclusive-content" "custom-emoji" "analytics" "early-access")
                    (list "basic-access" "standard-messages"))
      })
    
    ;; Update creator subscriber count
    (map-set creator-profiles
      { creator: creator }
      (merge creator-profile {
        subscriber-count: (+ (get subscriber-count creator-profile) u1)
      }))
    
    (ok true)))

;; List message for sale in marketplace
(define-public (list-message-for-sale (message-id uint) (price uint))
  (let ((seller tx-sender)
        (msg (unwrap! (map-get? paid-messages { id: message-id }) ERR_MESSAGE_NOT_FOUND)))
    
    ;; Only message owner can list for sale
    (asserts! (or (is-eq seller (get sender msg)) (is-eq seller (get recipient msg))) ERR_NOT_AUTHORIZED)
    (asserts! (get resellable msg) ERR_NOT_AUTHORIZED)
    
    (map-set message-marketplace
      { message-id: message-id }
      {
        seller: seller,
        price: price,
        listed-at: stacks-block-height,
        exclusive-access: (get exclusive msg),
        view-count: u0,
        highest-bidder: none,
        highest-bid: u0
      })
    
    (ok true)))

;; Purchase message from marketplace
(define-public (purchase-marketplace-message (message-id uint))
  (let ((buyer tx-sender)
        (listing (unwrap! (map-get? message-marketplace { message-id: message-id }) ERR_MESSAGE_NOT_FOUND))
        (msg (unwrap! (map-get? paid-messages { id: message-id }) ERR_MESSAGE_NOT_FOUND))
        (price (get price listing))
        (platform-fee (/ (* price PLATFORM_FEE_PERCENT) u100))
        (seller-earnings (- price platform-fee))
        (royalty (/ (* price (get royalty-percent msg)) u100)))
    
    ;; Transfer payment
    (try! (stx-transfer? price buyer (get seller listing)))
    (try! (stx-transfer? platform-fee (get seller listing) (var-get platform-treasury)))
    (try! (stx-transfer? royalty (get seller listing) (get recipient msg))) ;; Creator royalty
    
    ;; Remove from marketplace
    (map-delete message-marketplace { message-id: message-id })
    
    (print {
      event: "marketplace-message-purchased",
      message-id: message-id,
      buyer: buyer,
      price: price
    })
    
    (ok true)))

;; Send tip to creator
(define-public (send-tip (recipient principal) 
                       (amount uint) 
                       (message (optional (string-utf8 100)))
                       (public bool))
  (let ((tipper tx-sender)
        (tip-id stacks-block-height)) ;; Simple tip ID
    
    (try! (stx-transfer? amount tipper recipient))
    
    (map-set tips
      { tipper: tipper, recipient: recipient, tip-id: tip-id }
      {
        amount: amount,
        message: message,
        timestamp: stacks-block-height,
        public: public
      })
    
    (print {
      event: "tip-sent",
      tipper: (if public (some tipper) none),
      recipient: recipient,
      amount: amount
    })
    
    (ok tip-id)))

;; Helper functions
(define-private (get-next-message-id)
  (let ((current-id (var-get next-message-id)))
    (var-set next-message-id (+ current-id u1))
    current-id))

(define-private (get-next-nft-id)
  (let ((current-id (var-get next-nft-id)))
    (var-set next-nft-id (+ current-id u1))
    current-id))

;; Read-only functions
(define-read-only (get-creator-profile (creator principal))
  (map-get? creator-profiles { creator: creator }))

(define-read-only (get-paid-message (message-id uint))
  (map-get? paid-messages { id: message-id }))

(define-read-only (get-subscription (subscriber principal) (creator principal))
  (map-get? subscriptions { subscriber: subscriber, creator: creator }))

(define-read-only (get-marketplace-listing (message-id uint))
  (map-get? message-marketplace { message-id: message-id }))

(define-read-only (get-creator-revenue (creator principal) (period uint))
  (map-get? creator-revenue { creator: creator, period: period }))

(define-read-only (get-message-nft (nft-id uint))
  (map-get? message-nfts { nft-id: nft-id }))

(define-read-only (calculate-message-cost (recipient principal) (tip uint))
  (match (map-get? creator-profiles { creator: recipient })
    profile (+ (get message-price profile) tip)
    MIN_MESSAGE_PRICE))

(define-read-only (is-subscribed (subscriber principal) (creator principal))
  (match (map-get? subscriptions { subscriber: subscriber, creator: creator })
    sub (> (get expires-at sub) stacks-block-height)
    false))